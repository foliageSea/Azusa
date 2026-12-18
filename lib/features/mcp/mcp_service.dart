import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../core/settings/naming_format.dart';
import '../../core/settings/naming_language.dart';
import '../../core/settings/settings.dart';
import '../../core/window/desktop_window.dart';
import '../organizer/ai/agent.dart';
import '../organizer/ai/tmdb.dart';
import '../organizer/connections/connection_settings.dart';
import '../organizer/connections/file_server_connections.dart';
import '../organizer/file_server/file_server.dart';
import '../organizer/file_server/file_server_connection.dart';
import '../organizer/file_server/file_server_factory.dart';
import '../organizer/history/execution_history.dart';
import '../organizer/history/history_entry.dart';
import '../organizer/organizer_state.dart';
import 'azusa_mcp_tools.dart';
import 'mcp_server.dart';
import 'mcp_settings.dart';

enum McpServerStatus { stopped, starting, running, error }

class McpServerState {
  const McpServerState({
    this.status = McpServerStatus.stopped,
    this.port,
    this.error,
  });

  final McpServerStatus status;
  final int? port;
  final String? error;

  bool get running => status == McpServerStatus.running;
  String? get streamableHttpUrl =>
      port == null ? null : 'http://${McpSettings.host}:$port/mcp';
  String? get sseUrl =>
      port == null ? null : 'http://${McpSettings.host}:$port/sse';
}

class _RiverpodMcpBackend implements AzusaMcpBackend {
  _RiverpodMcpBackend(this.ref);

  final Ref ref;

  @override
  Future<ConnectionSettings> loadConnectionSettings() =>
      ref.read(connectionSettingsProvider.future);

  @override
  AppSettings loadAppSettings() => ref.read(settingsProvider);

  @override
  bool allowWrites() =>
      ref.read(mcpSettingsProvider).asData?.value.allowWrites ?? false;

  @override
  Future<List<FileServerConnection>> listFileServers() => ref
      .read(fileServerConnectionsRepositoryProvider)
      .load(includePasswords: false);

  @override
  Future<FileServerConnection> resolveFileServerWithPassword(
    FileServerConnection connection,
  ) => ref
      .read(fileServerConnectionsRepositoryProvider)
      .withPassword(connection);

  @override
  FileServerFactory get fileServerFactory =>
      ref.read(fileServerFactoryProvider);

  @override
  FileServerClient createFileServerClient(ConnectionSettings settings) =>
      ref.read(fileServerClientProvider)(settings);

  @override
  TmdbClient createTmdbClient(
    ConnectionSettings settings,
    NamingLanguage namingLanguage,
  ) => TmdbClient(settings, namingLanguage: namingLanguage);

  @override
  RenameAgent createRenameAgent(
    ConnectionSettings settings,
    FileServerClient client,
    TmdbClient tmdb,
    NamingFormat namingFormat,
  ) => RenameAgent(settings, client, tmdb, namingFormat: namingFormat);

  @override
  Future<void> appendHistory(String record, {HistoryServer? server}) async {
    await ref
        .read(executionHistoryRepositoryProvider)
        .append(record, server: server);
    ref.invalidate(executionHistoryProvider);
  }
}

final mcpSupportedProvider = Provider<bool>((ref) => isDesktop);

final mcpServerProvider =
    NotifierProvider<McpServerController, McpServerState>(
      McpServerController.new,
    );

class McpServerController extends Notifier<McpServerState> {
  final Logger _log = Logger('McpServerController');
  AzusaMcpServer? _server;
  McpSettings? _appliedSettings;
  Future<void> _pending = Future.value();

  @override
  McpServerState build() {
    if (!ref.watch(mcpSupportedProvider)) {
      return const McpServerState();
    }

    ref.onDispose(() {
      final server = _server;
      _server = null;
      _appliedSettings = null;
      if (server != null) unawaited(server.stop());
    });

    ref.listen<AsyncValue<McpSettings>>(
      mcpSettingsProvider,
      (_, next) {
        next.whenData(_sync);
      },
      fireImmediately: true,
    );

    return const McpServerState();
  }

  Future<void> restart() {
    final current = ref.read(mcpSettingsProvider).asData?.value;
    if (current == null) return Future.value();
    return _enqueue(() => _apply(current, forceRestart: true));
  }

  void _sync(McpSettings settings) {
    unawaited(_enqueue(() => _apply(settings)));
  }

  Future<void> _enqueue(Future<void> Function() task) {
    final next = _pending.then((_) => task());
    _pending = next.catchError((Object error, StackTrace stack) {
      _log.warning('MCP server transition failed', error, stack);
    });
    return next;
  }

  Future<void> _apply(
    McpSettings settings, {
    bool forceRestart = false,
  }) async {
    if (!ref.mounted) return;
    if (!settings.enabled) {
      await _stopInternal();
      _appliedSettings = settings;
      if (ref.mounted) state = const McpServerState();
      return;
    }

    final needsRestart =
        forceRestart ||
        _server == null ||
        !_server!.running ||
        _appliedSettings?.port != settings.port ||
        _appliedSettings?.authToken != settings.authToken;

    if (!needsRestart) {
      _appliedSettings = settings;
      return;
    }

    await _stopInternal();
    if (!ref.mounted) return;
    state = McpServerState(
      status: McpServerStatus.starting,
      port: settings.port,
    );

    final toolchain = AzusaMcpToolchain(_RiverpodMcpBackend(ref));
    final server = AzusaMcpServer(
      tools: toolchain.buildTools(),
      instructions: AzusaMcpToolchain.serverInstructions,
      authToken: settings.authToken,
    );

    try {
      final boundPort = await server.start(port: settings.port);
      if (!ref.mounted) {
        await server.stop();
        return;
      }
      _server = server;
      _appliedSettings = settings;
      state = McpServerState(
        status: McpServerStatus.running,
        port: boundPort,
      );
    } catch (error, stack) {
      _log.warning('Failed to start MCP server on port ${settings.port}', error, stack);
      await server.stop();
      if (!ref.mounted) return;
      _appliedSettings = null;
      state = McpServerState(
        status: McpServerStatus.error,
        port: settings.port,
        error: error.toString(),
      );
    }
  }

  Future<void> _stopInternal() async {
    final server = _server;
    _server = null;
    if (server != null) {
      await server.stop();
    }
  }
}

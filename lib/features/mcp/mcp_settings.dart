import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/settings/settings.dart';
import '../organizer/connections/credential_vault.dart';

class McpSettings {
  const McpSettings({
    this.enabled = false,
    this.port = defaultPort,
    this.allowWrites = false,
    this.authToken = '',
  });

  static const int defaultPort = 37420;
  static const int minPort = 1024;
  static const int maxPort = 65535;
  static const String host = '127.0.0.1';

  final bool enabled;
  final int port;
  final bool allowWrites;
  final String authToken;

  String get baseUrl => 'http://$host:$port';
  String get streamableHttpUrl => '$baseUrl/mcp';
  String get sseUrl => '$baseUrl/sse';

  McpSettings copyWith({
    bool? enabled,
    int? port,
    bool? allowWrites,
    String? authToken,
  }) => McpSettings(
    enabled: enabled ?? this.enabled,
    port: port ?? this.port,
    allowWrites: allowWrites ?? this.allowWrites,
    authToken: authToken ?? this.authToken,
  );

  static int normalizePort(Object? value) {
    if (value is int && value >= minPort && value <= maxPort) return value;
    if (value is num && value.isFinite) {
      final parsed = value.toInt();
      if (parsed >= minPort && parsed <= maxPort) return parsed;
    }
    return defaultPort;
  }

  Map<String, Object> toJson() => {
    'enabled': enabled,
    'port': port,
    'allowWrites': allowWrites,
  };

  factory McpSettings.fromJson(
    Map<String, dynamic> json, {
    String authToken = '',
  }) => McpSettings(
    enabled: json['enabled'] == true,
    port: normalizePort(json['port']),
    allowWrites: json['allowWrites'] == true,
    authToken: authToken,
  );

  @override
  bool operator ==(Object other) =>
      other is McpSettings &&
      other.enabled == enabled &&
      other.port == port &&
      other.allowWrites == allowWrites &&
      other.authToken == authToken;

  @override
  int get hashCode => Object.hash(enabled, port, allowWrites, authToken);
}

class McpSettingsRepository {
  McpSettingsRepository(this.preferences, this.secrets);

  final SharedPreferencesAsync preferences;
  final FlutterSecureStorage secrets;

  CredentialVault get credentials => CredentialVault.forStorage(secrets);

  static const _key = 'azusa.mcp.v1';
  static const _tokenKey = 'azusa.mcpToken';

  Future<McpSettings> load() async {
    final raw = await preferences.getString(_key);
    final data = raw == null
        ? <String, dynamic>{}
        : jsonDecode(raw) as Map<String, dynamic>;
    final token = await credentials.read(_tokenKey) ?? '';
    return McpSettings.fromJson(data, authToken: token);
  }

  Future<void> save(McpSettings value) async {
    if (value.port < McpSettings.minPort || value.port > McpSettings.maxPort) {
      throw const FormatException('端口号必须在 1024 到 65535 之间');
    }
    await credentials.update({
      _tokenKey: value.authToken.trim().isEmpty ? null : value.authToken.trim(),
    });
    await preferences.setString(_key, jsonEncode(value.toJson()));
  }
}

final mcpSettingsRepositoryProvider = Provider<McpSettingsRepository>((ref) {
  final storage = Platform.isMacOS
      ? const FlutterSecureStorage(mOptions: CredentialVault.macOsOptions)
      : const FlutterSecureStorage();
  return McpSettingsRepository(ref.watch(preferencesProvider), storage);
});

final mcpSettingsProvider =
    AsyncNotifierProvider<McpSettingsController, McpSettings>(
      McpSettingsController.new,
    );

class McpSettingsController extends AsyncNotifier<McpSettings> {
  @override
  Future<McpSettings> build() => ref.read(mcpSettingsRepositoryProvider).load();

  Future<void> save(McpSettings next) async {
    final normalized = next.copyWith(authToken: next.authToken.trim());
    await ref.read(mcpSettingsRepositoryProvider).save(normalized);
    state = AsyncData(normalized);
  }
}

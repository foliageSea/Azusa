import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:azusa/core/settings/naming_format.dart';
import 'package:azusa/core/settings/naming_language.dart';
import 'package:azusa/core/settings/settings.dart';
import 'package:azusa/features/mcp/azusa_mcp_tools.dart';
import 'package:azusa/features/mcp/mcp_server.dart';
import 'package:azusa/features/organizer/ai/agent.dart';
import 'package:azusa/features/organizer/ai/tmdb.dart';
import 'package:azusa/features/organizer/connections/connection_settings.dart';
import 'package:azusa/features/organizer/connections/webdav_connections.dart';
import 'package:azusa/features/organizer/file_server/file_server.dart';
import 'package:azusa/features/organizer/file_server/file_server_connection.dart';
import 'package:azusa/features/organizer/file_server/file_server_factory.dart';
import 'package:azusa/features/organizer/file_server/file_server_paths.dart';
import 'package:azusa/features/organizer/history/history_entry.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryFileServer extends FileServerClient {
  _InMemoryFileServer(Map<String, FileServerEntry> initial)
    : _entries = Map<String, FileServerEntry>.of(initial);

  final Map<String, FileServerEntry> _entries;

  @override
  String get root => '/media/';

  @override
  String normalize(String path) {
    final canonical = canonicalFileServerPath(path);
    if (!canonical.startsWith(root)) {
      throw const FormatException('路径超出根目录');
    }
    return canonical;
  }

  @override
  Future<List<FileServerEntry>> list(String path) async {
    final normalized = normalize(path.endsWith('/') ? path : '$path/');
    return _entries.values.where((entry) {
      if (entry.path == normalized || !entry.path.startsWith(normalized)) {
        return false;
      }
      final rest = entry.path.substring(normalized.length);
      if (entry.directory) {
        return rest.endsWith('/') &&
            !rest.substring(0, rest.length - 1).contains('/');
      }
      return !rest.contains('/');
    }).toList();
  }

  @override
  Future<List<FileServerEntry>> listAll(String path) => list(path);

  @override
  Future<FileServerEntry?> stat(String path) async => _entries[normalize(path)];

  @override
  Future<void> move(String from, String to, {String? versionToken}) async {
    final source = normalize(from);
    final target = normalize(to);
    final existing = _entries.remove(source);
    if (existing == null) throw StateError('源文件不存在');
    if (_entries.containsKey(target)) throw StateError('目标文件已存在');
    _entries[target] = FileServerEntry(
      target,
      existing.directory,
      size: existing.size,
      modified: existing.modified,
      versionToken: existing.versionToken,
    );
  }

  @override
  Future<void> mkdir(String path) async {
    final normalized = normalize(path.endsWith('/') ? path : '$path/');
    _entries.putIfAbsent(normalized, () => FileServerEntry(normalized, true));
  }

  @override
  Future<void> remove(String path) async {
    _entries.remove(normalize(path));
  }

  @override
  Future<void> upload(String path, Stream<List<int>> bytes, int length) async {}

  @override
  Future<void> download(String path, String destination) async {}

  @override
  void close() {}
}

class _FakeTmdbClient extends TmdbClient {
  _FakeTmdbClient(super.settings, {super.namingLanguage}) : super(client: Dio());

  @override
  Future<List<Map<String, dynamic>>> search(String query) async => [
    {'id': 1399, 'name': 'Game of Thrones', 'first_air_date': '2011-04-17'},
  ];

  @override
  Future<List<Map<String, dynamic>>> searchMovies(
    String query, {
    int? year,
  }) async => [
    {'id': 27205, 'title': 'Inception', 'release_date': '2010-07-16'},
  ];

  @override
  Future<Map<String, dynamic>> movie(int id) async => {
    'id': id,
    'title': 'Inception',
    'release_date': '2010-07-16',
  };

  @override
  Future<List<Map<String, dynamic>>> season(int id, int number) async => [
    {
      'id': 63056,
      'name': 'Winter Is Coming',
      'season_number': number,
      'episode_number': 1,
      'air_date': '2011-04-17',
    },
  ];
}

class _FakeMcpBackend implements AzusaMcpBackend {
  _FakeMcpBackend({required this.fileServer});

  final _InMemoryFileServer fileServer;
  bool writesAllowed = false;
  final List<({String record, HistoryServer? server})> history = [];

  final _connection = const WebDavConnection(
    id: 'conn-1',
    name: 'NAS WebDAV',
    url: 'https://nas.local/media/',
    username: 'admin',
    password: 'super-secret-password',
  );

  @override
  Future<ConnectionSettings> loadConnectionSettings() async =>
      ConnectionSettings(
        fileServerConnection: _connection,
        tmdbToken: 'fake-tmdb-token',
      );

  @override
  AppSettings loadAppSettings() => const AppSettings();

  @override
  bool allowWrites() => writesAllowed;

  @override
  Future<List<FileServerConnection>> listFileServers() async => [
    WebDavConnection(
      id: _connection.id,
      name: _connection.name,
      url: _connection.url,
      username: _connection.username,
    ),
  ];

  @override
  Future<FileServerConnection> resolveFileServerWithPassword(
    FileServerConnection connection,
  ) async => _connection;

  @override
  FileServerFactory get fileServerFactory => defaultFileServerFactory;

  @override
  FileServerClient createFileServerClient(ConnectionSettings settings) =>
      fileServer;

  @override
  TmdbClient createTmdbClient(
    ConnectionSettings settings,
    NamingLanguage namingLanguage,
  ) => _FakeTmdbClient(settings, namingLanguage: namingLanguage);

  @override
  RenameAgent createRenameAgent(
    ConnectionSettings settings,
    FileServerClient client,
    TmdbClient tmdb,
    NamingFormat namingFormat,
  ) => RenameAgent(settings, client, tmdb, namingFormat: namingFormat);

  @override
  Future<void> appendHistory(String record, {HistoryServer? server}) async {
    history.add((record: record, server: server));
  }
}

Future<({int statusCode, Map<String, String> headers, String body})> _httpPost(
  Uri uri,
  Object jsonBody, {
  Map<String, String> headers = const {},
}) async {
  final client = HttpClient();
  try {
    final request = await client.postUrl(uri);
    request.headers.contentType = ContentType.json;
    headers.forEach(request.headers.set);
    request.write(jsonEncode(jsonBody));
    final response = await request.close();
    final body = await utf8.decodeStream(response);
    final responseHeaders = <String, String>{};
    response.headers.forEach((name, values) {
      responseHeaders[name.toLowerCase()] = values.join(', ');
    });
    return (
      statusCode: response.statusCode,
      headers: responseHeaders,
      body: body,
    );
  } finally {
    client.close(force: true);
  }
}

void main() {
  late _InMemoryFileServer fileServer;
  late _FakeMcpBackend backend;
  late AzusaMcpServer server;
  late int port;

  setUp(() async {
    fileServer = _InMemoryFileServer({
      '/media/': const FileServerEntry('/media/', true),
      '/media/movies/': const FileServerEntry('/media/movies/', true),
      '/media/movies/inception.2010.mkv': const FileServerEntry(
        '/media/movies/inception.2010.mkv',
        false,
        size: 1024,
        modified: '2026-01-01',
      ),
    });
    backend = _FakeMcpBackend(fileServer: fileServer);
    server = AzusaMcpServer(
      tools: AzusaMcpToolchain(backend).buildTools(),
      instructions: AzusaMcpToolchain.serverInstructions,
      authToken: 'test-token-123',
    );
    port = await server.start(port: 0);
  });

  tearDown(() async {
    await server.stop();
  });

  test('Streamable HTTP lifecycle, auth, origin check, and read tools', () async {
    final mcpUri = Uri.parse('http://127.0.0.1:$port/mcp');

    // Missing Bearer token -> 401
    final unauth = await _httpPost(mcpUri, {
      'jsonrpc': '2.0',
      'id': 1,
      'method': 'ping',
    });
    expect(unauth.statusCode, HttpStatus.unauthorized);

    // Cross-origin browser request -> 403
    final evilOrigin = await _httpPost(
      mcpUri,
      {'jsonrpc': '2.0', 'id': 1, 'method': 'ping'},
      headers: {
        'Authorization': 'Bearer test-token-123',
        'Origin': 'https://evil.example',
      },
    );
    expect(evilOrigin.statusCode, HttpStatus.forbidden);

    final authHeaders = {'Authorization': 'Bearer test-token-123'};

    // Initialize
    final init = await _httpPost(
      mcpUri,
      {
        'jsonrpc': '2.0',
        'id': 1,
        'method': 'initialize',
        'params': {
          'protocolVersion': '2025-03-26',
          'capabilities': <String, Object>{},
          'clientInfo': {'name': 'test-client', 'version': '0.1.0'},
        },
      },
      headers: authHeaders,
    );
    expect(init.statusCode, HttpStatus.ok);
    final sessionId = init.headers['mcp-session-id'];
    expect(sessionId, isNotNull);
    final initJson = jsonDecode(init.body) as Map<String, dynamic>;
    expect(initJson['result']['protocolVersion'], '2025-03-26');
    expect(initJson['result']['serverInfo']['name'], 'azusa');

    final sessionHeaders = {...authHeaders, 'Mcp-Session-Id': sessionId!};

    // Notification returns 202
    final initialized = await _httpPost(
      mcpUri,
      {'jsonrpc': '2.0', 'method': 'notifications/initialized'},
      headers: sessionHeaders,
    );
    expect(initialized.statusCode, HttpStatus.accepted);

    // tools/list
    final listTools = await _httpPost(
      mcpUri,
      {'jsonrpc': '2.0', 'id': 2, 'method': 'tools/list'},
      headers: sessionHeaders,
    );
    expect(listTools.statusCode, HttpStatus.ok);
    final toolsJson = jsonDecode(listTools.body) as Map<String, dynamic>;
    final toolNames = (toolsJson['result']['tools'] as List)
        .map((t) => (t as Map)['name'])
        .toList();
    expect(
      toolNames,
      containsAll([
        'list_file_servers',
        'list_directory',
        'scan_directory',
        'search_tmdb_tv',
        'search_tmdb_movie',
        'get_tmdb_movie',
        'get_tmdb_season',
        'propose_rename_plan',
        'validate_rename_plan',
        'execute_rename_plan',
      ]),
    );

    // list_file_servers must not expose passwords
    final serversCall = await _httpPost(
      mcpUri,
      {
        'jsonrpc': '2.0',
        'id': 3,
        'method': 'tools/call',
        'params': {'name': 'list_file_servers', 'arguments': <String, Object>{}},
      },
      headers: sessionHeaders,
    );
    expect(serversCall.statusCode, HttpStatus.ok);
    expect(serversCall.body, isNot(contains('super-secret-password')));
    final serversData =
        (jsonDecode(serversCall.body) as Map<String, dynamic>)['result']
            ['structuredContent'] as Map<String, dynamic>;
    expect(serversData['activeConnectionId'], 'conn-1');
    expect((serversData['servers'] as List).length, 1);

    // scan_directory
    final scanCall = await _httpPost(
      mcpUri,
      {
        'jsonrpc': '2.0',
        'id': 4,
        'method': 'tools/call',
        'params': {
          'name': 'scan_directory',
          'arguments': {'path': '/media/', 'recursive': true},
        },
      },
      headers: sessionHeaders,
    );
    expect(scanCall.statusCode, HttpStatus.ok);
    final scanData =
        (jsonDecode(scanCall.body) as Map<String, dynamic>)['result']
            ['structuredContent'] as Map<String, dynamic>;
    expect(scanData['totalCount'], 2);

    // search_tmdb_movie
    final tmdbCall = await _httpPost(
      mcpUri,
      {
        'jsonrpc': '2.0',
        'id': 5,
        'method': 'tools/call',
        'params': {
          'name': 'search_tmdb_movie',
          'arguments': {'query': 'Inception', 'year': 2010},
        },
      },
      headers: sessionHeaders,
    );
    expect(tmdbCall.statusCode, HttpStatus.ok);
    final tmdbData =
        (jsonDecode(tmdbCall.body) as Map<String, dynamic>)['result']
            ['structuredContent'] as Map<String, dynamic>;
    expect((tmdbData['results'] as List).first['id'], 27205);

    // DELETE /mcp ends session
    final client = HttpClient();
    try {
      final delReq = await client.deleteUrl(mcpUri);
      sessionHeaders.forEach(delReq.headers.set);
      final delRes = await delReq.close();
      expect(delRes.statusCode, HttpStatus.noContent);
    } finally {
      client.close(force: true);
    }

    // Reusing deleted session returns 404
    final stale = await _httpPost(
      mcpUri,
      {'jsonrpc': '2.0', 'id': 6, 'method': 'ping'},
      headers: sessionHeaders,
    );
    expect(stale.statusCode, HttpStatus.notFound);
  });

  test('execute_rename_plan respects allowWrites safety gate', () async {
    final mcpUri = Uri.parse('http://127.0.0.1:$port/mcp');
    final authHeaders = {'Authorization': 'Bearer test-token-123'};

    final renameArgs = {
      'items': [
        {
          'source': '/media/movies/inception.2010.mkv',
          'targetName': 'Inception (2010).mkv',
        },
      ],
    };

    // Validate works in read-only mode
    final validateRes = await _httpPost(
      mcpUri,
      {
        'jsonrpc': '2.0',
        'id': 1,
        'method': 'tools/call',
        'params': {'name': 'validate_rename_plan', 'arguments': renameArgs},
      },
      headers: authHeaders,
    );
    final validateJson = jsonDecode(validateRes.body) as Map<String, dynamic>;
    expect(validateJson['result']['isError'], isFalse);
    expect(validateJson['result']['structuredContent']['valid'], isTrue);

    // Execute is blocked when allowWrites == false
    final blockedRes = await _httpPost(
      mcpUri,
      {
        'jsonrpc': '2.0',
        'id': 2,
        'method': 'tools/call',
        'params': {'name': 'execute_rename_plan', 'arguments': renameArgs},
      },
      headers: authHeaders,
    );
    final blockedJson = jsonDecode(blockedRes.body) as Map<String, dynamic>;
    expect(blockedJson['result']['isError'], isTrue);
    expect(
      await fileServer.stat('/media/movies/inception.2010.mkv'),
      isNotNull,
    );

    // Enable writes -> execute succeeds and appends history
    backend.writesAllowed = true;
    final execRes = await _httpPost(
      mcpUri,
      {
        'jsonrpc': '2.0',
        'id': 3,
        'method': 'tools/call',
        'params': {'name': 'execute_rename_plan', 'arguments': renameArgs},
      },
      headers: authHeaders,
    );
    final execJson = jsonDecode(execRes.body) as Map<String, dynamic>;
    expect(execJson['result']['isError'], isFalse);
    expect(execJson['result']['structuredContent']['success'], isTrue);
    expect(execJson['result']['structuredContent']['completedCount'], 1);
    expect(
      await fileServer.stat('/media/movies/Inception%20(2010).mkv'),
      isNotNull,
    );
    expect(backend.history.length, 2);
    final parsedHistory = HistoryEntry.fromStoredRecords([
      for (final item in backend.history)
        ExecutionHistoryRecord(item.record, server: item.server),
    ]);
    expect(parsedHistory.length, 1);
    expect(parsedHistory.single.isMcp, isTrue);
    expect(parsedHistory.single.completed, isTrue);
    expect(parsedHistory.single.source, '/media/movies/inception.2010.mkv');
    expect(parsedHistory.single.target, '/media/movies/Inception (2010).mkv');
  });

  test('Legacy HTTP+SSE (/sse + /messages) transport works end-to-end', () async {
    final sseClient = HttpClient();
    try {
      final request = await sseClient.getUrl(
        Uri.parse('http://127.0.0.1:$port/sse'),
      );
      request.headers.set('Authorization', 'Bearer test-token-123');
      final response = await request.close();
      expect(response.statusCode, HttpStatus.ok);
      expect(response.headers.contentType?.mimeType, 'text/event-stream');

      final endpointCompleter = Completer<String>();
      final messageCompleter = Completer<Map<String, dynamic>>();
      var currentEvent = '';

      final sub = response
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen((line) {
            if (line.startsWith('event:')) {
              currentEvent = line.substring('event:'.length).trim();
            } else if (line.startsWith('data:')) {
              final data = line.substring('data:'.length).trim();
              if (currentEvent == 'endpoint' && !endpointCompleter.isCompleted) {
                endpointCompleter.complete(data);
              } else if (currentEvent == 'message' &&
                  !messageCompleter.isCompleted) {
                messageCompleter.complete(
                  jsonDecode(data) as Map<String, dynamic>,
                );
              }
            }
          });

      final endpoint = await endpointCompleter.future.timeout(
        const Duration(seconds: 5),
      );
      expect(endpoint, startsWith('/messages?sessionId='));

      final postRes = await _httpPost(
        Uri.parse('http://127.0.0.1:$port$endpoint'),
        {
          'jsonrpc': '2.0',
          'id': 42,
          'method': 'initialize',
          'params': {'protocolVersion': '2024-11-05'},
        },
        headers: {'Authorization': 'Bearer test-token-123'},
      );
      expect(postRes.statusCode, HttpStatus.accepted);

      final sseMessage = await messageCompleter.future.timeout(
        const Duration(seconds: 5),
      );
      expect(sseMessage['id'], 42);
      expect(sseMessage['result']['protocolVersion'], '2024-11-05');
      expect(sseMessage['result']['serverInfo']['name'], 'azusa');

      await sub.cancel();
    } finally {
      sseClient.close(force: true);
    }
  });
}

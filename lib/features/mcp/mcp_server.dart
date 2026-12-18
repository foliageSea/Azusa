import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:logging/logging.dart';

typedef McpToolHandler =
    Future<Map<String, dynamic>> Function(Map<String, dynamic> arguments);

class McpToolAnnotations {
  const McpToolAnnotations({
    this.readOnlyHint = true,
    this.destructiveHint = false,
    this.idempotentHint = true,
    this.openWorldHint = false,
  });

  final bool readOnlyHint;
  final bool destructiveHint;
  final bool idempotentHint;
  final bool openWorldHint;

  Map<String, Object> toJson() => {
    'readOnlyHint': readOnlyHint,
    'destructiveHint': destructiveHint,
    'idempotentHint': idempotentHint,
    'openWorldHint': openWorldHint,
  };
}

class McpToolDefinition {
  const McpToolDefinition({
    required this.name,
    required this.description,
    required this.inputSchema,
    required this.handler,
    this.annotations = const McpToolAnnotations(),
  });

  final String name;
  final String description;
  final Map<String, dynamic> inputSchema;
  final McpToolHandler handler;
  final McpToolAnnotations annotations;

  Map<String, Object> toJson() => {
    'name': name,
    'description': description,
    'inputSchema': inputSchema,
    'annotations': annotations.toJson(),
  };
}

/// Domain or validation failure returned as an MCP tool error (`isError: true`).
class McpToolException implements Exception {
  const McpToolException(this.message);
  final String message;

  @override
  String toString() => message;
}

class _SseClient {
  _SseClient({required this.id, required this.response, required this.keepAlive});

  final String id;
  final HttpResponse response;
  final Timer keepAlive;
  bool closed = false;

  Future<void> sendEvent(String event, String data) async {
    if (closed) return;
    try {
      response.write('event: $event\n');
      for (final line in data.split('\n')) {
        response.write('data: $line\n');
      }
      response.write('\n');
      await response.flush();
    } catch (_) {
      close();
    }
  }

  void sendPing() {
    if (closed) return;
    try {
      response.write(': ping\n\n');
      unawaited(response.flush().catchError((Object _) => close()));
    } catch (_) {
      close();
    }
  }

  void close() {
    if (closed) return;
    closed = true;
    keepAlive.cancel();
    unawaited(response.close().catchError((Object _) {}));
  }
}

/// Local desktop MCP server supporting both Streamable HTTP (`/mcp`) and
/// legacy HTTP+SSE (`/sse` + `/messages`) transports over `dart:io` [HttpServer].
class AzusaMcpServer {
  AzusaMcpServer({
    required this.tools,
    this.serverName = 'azusa',
    this.serverVersion = '1.0.0',
    this.instructions = '',
    this.authToken = '',
    this.maxBodyBytes = 1024 * 1024,
    this.sseKeepAliveInterval = const Duration(seconds: 25),
    Logger? logger,
  }) : _log = logger ?? Logger('AzusaMcpServer');

  static const supportedProtocolVersions = ['2025-03-26', '2024-11-05'];

  final List<McpToolDefinition> tools;
  final String serverName;
  final String serverVersion;
  final String instructions;
  final String authToken;
  final int maxBodyBytes;
  final Duration sseKeepAliveInterval;
  final Logger _log;

  final Random _random = Random.secure();
  final Set<String> _streamableSessions = {};
  final Map<String, _SseClient> _sseClients = {};

  HttpServer? _server;

  bool get running => _server != null;
  int? get port => _server?.port;
  int get activeSessionCount => _streamableSessions.length + _sseClients.length;

  Future<int> start({
    InternetAddress? address,
    required int port,
  }) async {
    if (_server != null) return _server!.port;
    final bindAddress = address ?? InternetAddress.loopbackIPv4;
    final server = await HttpServer.bind(bindAddress, port);
    _server = server;
    _log.info('MCP server listening on http://${bindAddress.address}:${server.port}');
    unawaited(_serve(server));
    return server.port;
  }

  Future<void> stop() async {
    final server = _server;
    _server = null;
    for (final client in _sseClients.values.toList()) {
      client.close();
    }
    _sseClients.clear();
    _streamableSessions.clear();
    if (server != null) {
      await server.close(force: true);
      _log.info('MCP server stopped');
    }
  }

  Future<void> _serve(HttpServer server) async {
    try {
      await for (final request in server) {
        unawaited(_handleRequest(request));
      }
    } catch (error, stack) {
      if (_server != null) {
        _log.warning('MCP HTTP accept loop error', error, stack);
      }
    }
  }

  Future<void> _handleRequest(HttpRequest request) async {
    try {
      if (!_isAllowedOrigin(request.headers.value('origin'))) {
        await _sendJson(
          request.response,
          HttpStatus.forbidden,
          {'error': 'Origin not allowed'},
        );
        return;
      }

      final path = request.uri.path;
      if (path == '/health' && request.method == 'GET') {
        await _sendJson(request.response, HttpStatus.ok, {
          'status': 'ok',
          'name': serverName,
          'version': serverVersion,
        });
        return;
      }

      if (!_isAuthorized(request)) {
        request.response.headers.set(
          HttpHeaders.wwwAuthenticateHeader,
          'Bearer realm="$serverName"',
        );
        await _sendJson(
          request.response,
          HttpStatus.unauthorized,
          {'error': 'Unauthorized'},
        );
        return;
      }

      switch (path) {
        case '/mcp':
          await _handleStreamableHttp(request);
        case '/sse':
          await _handleSseConnect(request);
        case '/messages':
          await _handleSseMessage(request);
        default:
          await _sendJson(
            request.response,
            HttpStatus.notFound,
            {'error': 'Not found'},
          );
      }
    } catch (error, stack) {
      _log.warning('Unhandled MCP HTTP request error', error, stack);
      try {
        await _sendJson(
          request.response,
          HttpStatus.internalServerError,
          {'error': 'Internal server error'},
        );
      } catch (_) {}
    }
  }

  Future<void> _handleStreamableHttp(HttpRequest request) async {
    switch (request.method) {
      case 'POST':
        final payload = await _readJsonBody(request);
        if (payload == null) return;

        if (payload is Map<String, dynamic>) {
          final isInitialize = payload['method'] == 'initialize';
          String? sessionId = request.headers.value('mcp-session-id');
          if (isInitialize) {
            sessionId = _newSessionId();
            _streamableSessions.add(sessionId);
            request.response.headers.set('Mcp-Session-Id', sessionId);
          } else if (sessionId != null &&
              !_streamableSessions.contains(sessionId)) {
            await _sendJson(
              request.response,
              HttpStatus.notFound,
              _jsonRpcError(payload['id'], -32001, 'Session not found'),
            );
            return;
          }

          final result = await _dispatchJsonRpc(payload);
          if (result == null) {
            request.response.statusCode = HttpStatus.accepted;
            await request.response.close();
            return;
          }
          await _sendJson(request.response, HttpStatus.ok, result);
          return;
        }

        if (payload is List) {
          if (payload.isEmpty) {
            await _sendJson(
              request.response,
              HttpStatus.badRequest,
              _jsonRpcError(null, -32600, 'Empty batch request'),
            );
            return;
          }
          final sessionId = request.headers.value('mcp-session-id');
          if (sessionId != null && !_streamableSessions.contains(sessionId)) {
            await _sendJson(
              request.response,
              HttpStatus.notFound,
              _jsonRpcError(null, -32001, 'Session not found'),
            );
            return;
          }
          final responses = <Map<String, dynamic>>[];
          for (final item in payload) {
            if (item is! Map<String, dynamic>) {
              responses.add(
                _jsonRpcError(null, -32600, 'Invalid Request'),
              );
              continue;
            }
            if (item['method'] == 'initialize') {
              final nextSession = _newSessionId();
              _streamableSessions.add(nextSession);
              request.response.headers.set('Mcp-Session-Id', nextSession);
            }
            final response = await _dispatchJsonRpc(item);
            if (response != null) responses.add(response);
          }
          if (responses.isEmpty) {
            request.response.statusCode = HttpStatus.accepted;
            await request.response.close();
            return;
          }
          await _sendJson(request.response, HttpStatus.ok, responses);
          return;
        }

        await _sendJson(
          request.response,
          HttpStatus.badRequest,
          _jsonRpcError(null, -32600, 'Invalid Request'),
        );

      case 'GET':
        final accept = request.headers.value(HttpHeaders.acceptHeader) ?? '';
        if (!accept.contains('text/event-stream')) {
          request.response.headers.set(
            HttpHeaders.allowHeader,
            'POST, DELETE',
          );
          request.response.statusCode = HttpStatus.methodNotAllowed;
          await request.response.close();
          return;
        }
        final sessionId = request.headers.value('mcp-session-id');
        if (sessionId != null && !_streamableSessions.contains(sessionId)) {
          await _sendJson(
            request.response,
            HttpStatus.notFound,
            {'error': 'Session not found'},
          );
          return;
        }
        final id = sessionId ?? _newSessionId();
        _streamableSessions.add(id);
        final client = _openSseResponse(request.response, id);
        request.response.done.whenComplete(() {
          client.close();
          _sseClients.remove(id);
        });

      case 'DELETE':
        final sessionId = request.headers.value('mcp-session-id');
        if (sessionId != null) {
          _streamableSessions.remove(sessionId);
          _sseClients.remove(sessionId)?.close();
        }
        request.response.statusCode = HttpStatus.noContent;
        await request.response.close();

      default:
        request.response.headers.set(
          HttpHeaders.allowHeader,
          'GET, POST, DELETE',
        );
        request.response.statusCode = HttpStatus.methodNotAllowed;
        await request.response.close();
    }
  }

  Future<void> _handleSseConnect(HttpRequest request) async {
    if (request.method != 'GET') {
      request.response.headers.set(HttpHeaders.allowHeader, 'GET');
      request.response.statusCode = HttpStatus.methodNotAllowed;
      await request.response.close();
      return;
    }

    final sessionId = _newSessionId();
    final client = _openSseResponse(request.response, sessionId);
    _sseClients[sessionId] = client;
    request.response.done.whenComplete(() {
      client.close();
      _sseClients.remove(sessionId);
    });
    await client.sendEvent('endpoint', '/messages?sessionId=$sessionId');
  }

  Future<void> _handleSseMessage(HttpRequest request) async {
    if (request.method != 'POST') {
      request.response.headers.set(HttpHeaders.allowHeader, 'POST');
      request.response.statusCode = HttpStatus.methodNotAllowed;
      await request.response.close();
      return;
    }

    final sessionId = request.uri.queryParameters['sessionId'];
    final client = sessionId == null ? null : _sseClients[sessionId];
    if (client == null || client.closed) {
      await _sendJson(
        request.response,
        HttpStatus.notFound,
        {'error': 'Unknown or closed SSE session'},
      );
      return;
    }

    final payload = await _readJsonBody(request);
    if (payload == null) return;

    if (payload is Map<String, dynamic>) {
      request.response.statusCode = HttpStatus.accepted;
      await request.response.close();
      final response = await _dispatchJsonRpc(payload);
      if (response != null) {
        await client.sendEvent('message', jsonEncode(response));
      }
      return;
    }

    if (payload is List && payload.isNotEmpty) {
      request.response.statusCode = HttpStatus.accepted;
      await request.response.close();
      for (final item in payload) {
        if (item is Map<String, dynamic>) {
          final response = await _dispatchJsonRpc(item);
          if (response != null) {
            await client.sendEvent('message', jsonEncode(response));
          }
        }
      }
      return;
    }

    await _sendJson(
      request.response,
      HttpStatus.badRequest,
      _jsonRpcError(null, -32600, 'Invalid Request'),
    );
  }

  _SseClient _openSseResponse(HttpResponse response, String sessionId) {
    response.statusCode = HttpStatus.ok;
    response.bufferOutput = false;
    response.headers.set(HttpHeaders.contentTypeHeader, 'text/event-stream; charset=utf-8');
    response.headers.set(HttpHeaders.cacheControlHeader, 'no-cache, no-transform');
    response.headers.set(HttpHeaders.connectionHeader, 'keep-alive');
    response.headers.set('X-Accel-Buffering', 'no');
    late final _SseClient client;
    final timer = Timer.periodic(sseKeepAliveInterval, (_) => client.sendPing());
    client = _SseClient(id: sessionId, response: response, keepAlive: timer);
    return client;
  }

  Future<Object?> _readJsonBody(HttpRequest request) async {
    final builder = BytesBuilder(copy: false);
    await for (final chunk in request) {
      if (builder.length + chunk.length > maxBodyBytes) {
        await _sendJson(
          request.response,
          HttpStatus.requestEntityTooLarge,
          _jsonRpcError(null, -32600, 'Request body too large'),
        );
        return null;
      }
      builder.add(chunk);
    }
    try {
      return jsonDecode(utf8.decode(builder.takeBytes()));
    } on FormatException {
      await _sendJson(
        request.response,
        HttpStatus.badRequest,
        _jsonRpcError(null, -32700, 'Parse error'),
      );
      return null;
    }
  }

  Future<Map<String, dynamic>?> _dispatchJsonRpc(
    Map<String, dynamic> message,
  ) async {
    final hasId = message.containsKey('id');
    final id = message['id'];
    final method = message['method'];
    if (message['jsonrpc'] != '2.0' || method is! String) {
      return hasId ? _jsonRpcError(id, -32600, 'Invalid Request') : null;
    }
    final rawParams = message['params'];
    if (rawParams != null && rawParams is! Map<String, dynamic>) {
      return hasId ? _jsonRpcError(id, -32602, 'Invalid params') : null;
    }
    final params = rawParams as Map<String, dynamic>? ?? const {};

    // Notifications do not produce a JSON-RPC response.
    if (!hasId) {
      return null;
    }

    switch (method) {
      case 'initialize':
        final requested = params['protocolVersion'];
        final negotiated =
            requested is String && supportedProtocolVersions.contains(requested)
            ? requested
            : supportedProtocolVersions.first;
        return _jsonRpcResult(id, {
          'protocolVersion': negotiated,
          'capabilities': {
            'tools': {'listChanged': false},
          },
          'serverInfo': {
            'name': serverName,
            'version': serverVersion,
          },
          if (instructions.isNotEmpty) 'instructions': instructions,
        });

      case 'ping':
        return _jsonRpcResult(id, <String, dynamic>{});

      case 'tools/list':
        return _jsonRpcResult(id, {
          'tools': [for (final tool in tools) tool.toJson()],
        });

      case 'tools/call':
        final name = params['name'];
        if (name is! String || name.isEmpty) {
          return _jsonRpcError(id, -32602, 'Missing tool name');
        }
        final tool = tools.where((t) => t.name == name).firstOrNull;
        if (tool == null) {
          return _jsonRpcError(id, -32602, 'Unknown tool: $name');
        }
        final rawArgs = params['arguments'];
        if (rawArgs != null && rawArgs is! Map<String, dynamic>) {
          return _jsonRpcError(id, -32602, 'Tool arguments must be an object');
        }
        final arguments = rawArgs as Map<String, dynamic>? ?? const {};
        try {
          final result = await tool.handler(arguments);
          return _jsonRpcResult(id, {
            'content': [
              {'type': 'text', 'text': jsonEncode(result)},
            ],
            'structuredContent': result,
            'isError': false,
          });
        } on McpToolException catch (error) {
          return _jsonRpcResult(id, {
            'content': [
              {'type': 'text', 'text': error.message},
            ],
            'isError': true,
          });
        } catch (error, stack) {
          _log.warning('MCP tool "$name" failed', error, stack);
          return _jsonRpcResult(id, {
            'content': [
              {'type': 'text', 'text': _safeErrorMessage(error)},
            ],
            'isError': true,
          });
        }

      default:
        return _jsonRpcError(id, -32601, 'Method not found: $method');
    }
  }

  bool _isAuthorized(HttpRequest request) {
    final expected = authToken.trim();
    if (expected.isEmpty) return true;
    final header = request.headers.value(HttpHeaders.authorizationHeader);
    if (header == null || !header.startsWith('Bearer ')) return false;
    final actual = header.substring('Bearer '.length);
    return _constantTimeEquals(actual, expected);
  }

  static bool _isAllowedOrigin(String? origin) {
    if (origin == null || origin.isEmpty) return true;
    final uri = Uri.tryParse(origin);
    if (uri == null) return false;
    if (uri.scheme != 'http' && uri.scheme != 'https') return false;
    return uri.host == 'localhost' ||
        uri.host == '127.0.0.1' ||
        uri.host == '::1';
  }

  static bool _constantTimeEquals(String a, String b) {
    final bytesA = utf8.encode(a);
    final bytesB = utf8.encode(b);
    if (bytesA.length != bytesB.length) return false;
    var diff = 0;
    for (var i = 0; i < bytesA.length; i++) {
      diff |= bytesA[i] ^ bytesB[i];
    }
    return diff == 0;
  }

  String _newSessionId() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  Future<void> _sendJson(
    HttpResponse response,
    int statusCode,
    Object body,
  ) async {
    response.statusCode = statusCode;
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode(body));
    await response.close();
  }

  Map<String, dynamic> _jsonRpcResult(Object? id, Map<String, dynamic> result) => {
    'jsonrpc': '2.0',
    'id': id,
    'result': result,
  };

  Map<String, dynamic> _jsonRpcError(Object? id, int code, String message) => {
    'jsonrpc': '2.0',
    'id': id,
    'error': {'code': code, 'message': message},
  };

  static String _safeErrorMessage(Object error) {
    if (error is FormatException) return error.message;
    if (error is StateError) return error.message;
    return error.toString();
  }
}

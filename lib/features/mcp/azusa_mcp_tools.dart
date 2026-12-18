import '../../core/settings/naming_format.dart';
import '../../core/settings/naming_language.dart';
import '../../core/settings/settings.dart';
import '../organizer/ai/agent.dart';
import '../organizer/ai/ai_usage.dart';
import '../organizer/ai/tmdb.dart';
import '../organizer/connections/connection_settings.dart';
import '../organizer/connections/webdav_connections.dart';
import '../organizer/dav/directory_scan.dart';
import '../organizer/file_server/file_server.dart';
import '../organizer/file_server/file_server_connection.dart';
import '../organizer/file_server/file_server_factory.dart';
import '../organizer/file_server/file_server_paths.dart';
import '../organizer/history/history_entry.dart';
import '../organizer/rename_plan.dart';
import '../organizer/smb/smb_connection.dart';
import 'mcp_server.dart';

/// Backend adapter supplying Azusa services to MCP tools.
abstract interface class AzusaMcpBackend {
  Future<ConnectionSettings> loadConnectionSettings();
  AppSettings loadAppSettings();
  bool allowWrites();
  Future<List<FileServerConnection>> listFileServers();
  Future<FileServerConnection> resolveFileServerWithPassword(
    FileServerConnection connection,
  );
  FileServerFactory get fileServerFactory;
  FileServerClient createFileServerClient(ConnectionSettings settings);
  TmdbClient createTmdbClient(
    ConnectionSettings settings,
    NamingLanguage namingLanguage,
  );
  RenameAgent createRenameAgent(
    ConnectionSettings settings,
    FileServerClient client,
    TmdbClient tmdb,
    NamingFormat namingFormat,
  );
  Future<void> appendHistory(String record, {HistoryServer? server});
}

class AzusaMcpToolchain {
  AzusaMcpToolchain(this.backend);

  final AzusaMcpBackend backend;

  static const serverInstructions =
      'Azusa MCP server exposes NAS file browsing/scanning (WebDAV/SMB), '
      'TMDB movie/TV lookups, and media rename plan generation, validation, and execution. '
      'File paths are absolute percent-encoded server paths (directories end with "/"). '
      'Write operations (execute_rename_plan) are disabled by default unless enabled in Azusa Settings -> MCP.';

  List<McpToolDefinition> buildTools() => [
    McpToolDefinition(
      name: 'list_file_servers',
      description:
          'List all configured NAS file server connections (WebDAV and SMB) without exposing credentials.',
      inputSchema: const {
        'type': 'object',
        'properties': <String, Object>{},
        'additionalProperties': false,
      },
      annotations: const McpToolAnnotations(readOnlyHint: true),
      handler: _listFileServers,
    ),
    McpToolDefinition(
      name: 'list_directory',
      description:
          'List immediate child files and folders in a directory on the active or specified file server.',
      inputSchema: const {
        'type': 'object',
        'properties': {
          'path': {
            'type': 'string',
            'description':
                'Directory path to list (defaults to the connection root).',
          },
          'connection_id': {
            'type': 'string',
            'description':
                'Optional file server connection ID from list_file_servers (defaults to active server).',
          },
        },
        'additionalProperties': false,
      },
      annotations: const McpToolAnnotations(readOnlyHint: true),
      handler: _listDirectory,
    ),
    McpToolDefinition(
      name: 'scan_directory',
      description:
          'Scan files and directories under a path on the file server, optionally recursively.',
      inputSchema: const {
        'type': 'object',
        'properties': {
          'path': {
            'type': 'string',
            'description':
                'Root directory path to scan (defaults to the connection root).',
          },
          'recursive': {
            'type': 'boolean',
            'description': 'Whether to recursively descend into subdirectories (default: true).',
            'default': true,
          },
          'max_entries': {
            'type': 'integer',
            'description': 'Maximum number of entries to return (1-2000, default: 500).',
            'minimum': 1,
            'maximum': 2000,
            'default': 500,
          },
          'connection_id': {
            'type': 'string',
            'description':
                'Optional file server connection ID from list_file_servers (defaults to active server).',
          },
        },
        'additionalProperties': false,
      },
      annotations: const McpToolAnnotations(readOnlyHint: true),
      handler: _scanDirectory,
    ),
    McpToolDefinition(
      name: 'search_tmdb_tv',
      description: 'Search TMDB for TV series by title.',
      inputSchema: const {
        'type': 'object',
        'properties': {
          'query': {
            'type': 'string',
            'description': 'TV series title to search.',
          },
          'language': {
            'type': 'string',
            'description': 'Optional TMDB language code (e.g. zh-CN, en-US, ja-JP).',
          },
        },
        'required': ['query'],
        'additionalProperties': false,
      },
      annotations: const McpToolAnnotations(
        readOnlyHint: true,
        openWorldHint: true,
      ),
      handler: _searchTmdbTv,
    ),
    McpToolDefinition(
      name: 'search_tmdb_movie',
      description: 'Search TMDB for movies by title and optional release year.',
      inputSchema: const {
        'type': 'object',
        'properties': {
          'query': {
            'type': 'string',
            'description': 'Movie title to search.',
          },
          'year': {
            'type': 'integer',
            'description': 'Optional 4-digit release year.',
          },
          'language': {
            'type': 'string',
            'description': 'Optional TMDB language code (e.g. zh-CN, en-US, ja-JP).',
          },
        },
        'required': ['query'],
        'additionalProperties': false,
      },
      annotations: const McpToolAnnotations(
        readOnlyHint: true,
        openWorldHint: true,
      ),
      handler: _searchTmdbMovie,
    ),
    McpToolDefinition(
      name: 'get_tmdb_movie',
      description: 'Get movie details from TMDB by movie ID.',
      inputSchema: const {
        'type': 'object',
        'properties': {
          'movie_id': {
            'type': 'integer',
            'description': 'TMDB movie ID.',
          },
          'language': {
            'type': 'string',
            'description': 'Optional TMDB language code (e.g. zh-CN, en-US, ja-JP).',
          },
        },
        'required': ['movie_id'],
        'additionalProperties': false,
      },
      annotations: const McpToolAnnotations(
        readOnlyHint: true,
        openWorldHint: true,
      ),
      handler: _getTmdbMovie,
    ),
    McpToolDefinition(
      name: 'get_tmdb_season',
      description: 'Get TV season episodes from TMDB by series ID and season number.',
      inputSchema: const {
        'type': 'object',
        'properties': {
          'series_id': {
            'type': 'integer',
            'description': 'TMDB TV series ID.',
          },
          'season_number': {
            'type': 'integer',
            'description': 'Season number (0 for specials).',
          },
          'language': {
            'type': 'string',
            'description': 'Optional TMDB language code (e.g. zh-CN, en-US, ja-JP).',
          },
        },
        'required': ['series_id', 'season_number'],
        'additionalProperties': false,
      },
      annotations: const McpToolAnnotations(
        readOnlyHint: true,
        openWorldHint: true,
      ),
      handler: _getTmdbSeason,
    ),
    McpToolDefinition(
      name: 'propose_rename_plan',
      description:
          'Scan a directory and use Azusa configured AI + TMDB + naming rules to generate a preview rename plan without modifying any files.',
      inputSchema: const {
        'type': 'object',
        'properties': {
          'directory': {
            'type': 'string',
            'description': 'Directory path to analyze and propose renames for.',
          },
          'recursive': {
            'type': 'boolean',
            'description': 'Whether to scan subdirectories recursively (default: true).',
            'default': true,
          },
          'instruction': {
            'type': 'string',
            'description': 'Optional extra organizing instructions for the AI.',
          },
          'connection_id': {
            'type': 'string',
            'description':
                'Optional file server connection ID from list_file_servers (defaults to active server).',
          },
        },
        'required': ['directory'],
        'additionalProperties': false,
      },
      annotations: const McpToolAnnotations(
        readOnlyHint: true,
        openWorldHint: true,
      ),
      handler: _proposeRenamePlan,
    ),
    McpToolDefinition(
      name: 'validate_rename_plan',
      description:
          'Validate a list of rename/move items against current NAS files for conflicts, invalid names, or changed fingerprints without modifying any files.',
      inputSchema: _planItemsSchema(includeDescription: 'Items to validate.'),
      annotations: const McpToolAnnotations(readOnlyHint: true),
      handler: _validateRenamePlan,
    ),
    McpToolDefinition(
      name: 'execute_rename_plan',
      description:
          'Execute a validated rename/move plan on the NAS. Requires "Allow write operations" to be enabled in Azusa Settings -> MCP. Never overwrites existing files and records execution history.',
      inputSchema: _planItemsSchema(includeDescription: 'Items to execute.'),
      annotations: const McpToolAnnotations(
        readOnlyHint: false,
        destructiveHint: true,
        idempotentHint: false,
      ),
      handler: _executeRenamePlan,
    ),
  ];

  static Map<String, dynamic> _planItemsSchema({
    required String includeDescription,
  }) => {
    'type': 'object',
    'properties': {
      'connection_id': {
        'type': 'string',
        'description':
            'Optional file server connection ID from list_file_servers (defaults to active server).',
      },
      'items': {
        'type': 'array',
        'description': includeDescription,
        'items': {
          'type': 'object',
          'properties': {
            'source': {
              'type': 'string',
              'description': 'Absolute source file path on the file server.',
            },
            'targetName': {
              'type': 'string',
              'description': 'New file name (preserving original extension).',
            },
            'targetDirectory': {
              'type': 'string',
              'description': 'Optional target directory path (must start and end with "/").',
            },
            'scope': {
              'type': 'string',
              'description': 'Optional analyzed directory scope (required when creating new subdirectories).',
            },
            'destinationScope': {
              'type': 'string',
              'description': 'Optional destination scope (either scope or its immediate parent).',
            },
            'fingerprint': {
              'type': 'string',
              'description': 'Optional source fingerprint for optimistic concurrency checking.',
            },
            'versionToken': {
              'type': 'string',
              'description': 'Optional server version token for conditional move.',
            },
          },
          'required': ['source', 'targetName'],
          'additionalProperties': false,
        },
      },
    },
    'required': ['items'],
    'additionalProperties': false,
  };

  Future<Map<String, dynamic>> _listFileServers(
    Map<String, dynamic> args,
  ) async {
    final settings = await backend.loadConnectionSettings();
    final activeId = settings.connectionId;
    final connections = await backend.listFileServers();
    return {
      'activeConnectionId': activeId,
      'servers': [
        for (final connection in connections)
          _serializeConnection(connection, activeId: activeId),
      ],
    };
  }

  Future<Map<String, dynamic>> _listDirectory(Map<String, dynamic> args) async {
    final connectionId = _optionalString(args, 'connection_id');
    final rawPath = _optionalString(args, 'path');
    return _withFileServer(connectionId, (client, connection) async {
      final path = _resolveDirectoryPath(client, rawPath);
      final entries = await client.list(path);
      return {
        'connectionId': connection.id,
        'connectionName': connection.name,
        'path': path,
        'displayPath': displayFileServerPath(path),
        'count': entries.length,
        'entries': [for (final entry in entries) _serializeEntry(entry)],
      };
    });
  }

  Future<Map<String, dynamic>> _scanDirectory(Map<String, dynamic> args) async {
    final connectionId = _optionalString(args, 'connection_id');
    final rawPath = _optionalString(args, 'path');
    final recursive = _optionalBool(args, 'recursive') ?? true;
    final maxEntries = (_optionalInt(args, 'max_entries') ?? 500).clamp(
      1,
      2000,
    );
    return _withFileServer(connectionId, (client, connection) async {
      final path = _resolveDirectoryPath(client, rawPath);
      final entries = await scanMediaDirectories(
        client,
        path,
        recursive: recursive,
      );
      final truncated = entries.length > maxEntries;
      final slice = truncated ? entries.take(maxEntries).toList() : entries;
      return {
        'connectionId': connection.id,
        'connectionName': connection.name,
        'path': path,
        'displayPath': displayFileServerPath(path),
        'recursive': recursive,
        'totalCount': entries.length,
        'returnedCount': slice.length,
        'truncated': truncated,
        'entries': [for (final entry in slice) _serializeEntry(entry)],
      };
    });
  }

  Future<Map<String, dynamic>> _searchTmdbTv(Map<String, dynamic> args) async {
    final query = _requireString(args, 'query');
    final language = _resolveNamingLanguage(args['language']);
    return _withTmdb(language, (tmdb) async {
      final results = await tmdb.search(query);
      return {'query': query, 'language': language.code, 'results': results};
    });
  }

  Future<Map<String, dynamic>> _searchTmdbMovie(
    Map<String, dynamic> args,
  ) async {
    final query = _requireString(args, 'query');
    final year = _optionalInt(args, 'year');
    final language = _resolveNamingLanguage(args['language']);
    return _withTmdb(language, (tmdb) async {
      final results = await tmdb.searchMovies(query, year: year);
      return {
        'query': query,
        'year': ?year,
        'language': language.code,
        'results': results,
      };
    });
  }

  Future<Map<String, dynamic>> _getTmdbMovie(Map<String, dynamic> args) async {
    final movieId = _requireInt(args, 'movie_id');
    final language = _resolveNamingLanguage(args['language']);
    return _withTmdb(language, (tmdb) async {
      final movie = await tmdb.movie(movieId);
      return {'language': language.code, 'movie': movie};
    });
  }

  Future<Map<String, dynamic>> _getTmdbSeason(Map<String, dynamic> args) async {
    final seriesId = _requireInt(args, 'series_id');
    final seasonNumber = _requireInt(args, 'season_number');
    final language = _resolveNamingLanguage(args['language']);
    return _withTmdb(language, (tmdb) async {
      final episodes = await tmdb.season(seriesId, seasonNumber);
      return {
        'seriesId': seriesId,
        'seasonNumber': seasonNumber,
        'language': language.code,
        'episodes': episodes,
      };
    });
  }

  Future<Map<String, dynamic>> _proposeRenamePlan(
    Map<String, dynamic> args,
  ) async {
    final rawDirectory = _requireString(args, 'directory');
    final recursive = _optionalBool(args, 'recursive') ?? true;
    final instruction = _optionalString(args, 'instruction') ?? '';
    final connectionId = _optionalString(args, 'connection_id');

    final appSettings = backend.loadAppSettings();
    final (settings, connection) = await _resolveConnectionSettings(
      connectionId,
    );
    final client = backend.createFileServerClient(settings);
    final tmdb = backend.createTmdbClient(settings, appSettings.namingLanguage);
    final agent = backend.createRenameAgent(
      settings,
      client,
      tmdb,
      appSettings.namingFormat,
    );
    try {
      final directory = _resolveDirectoryPath(client, rawDirectory);
      final entries = await scanMediaDirectories(
        client,
        directory,
        recursive: recursive,
      );
      AiUsage? lastUsage;
      final items = await agent.propose(
        directory,
        entries,
        instruction: instruction,
        onUsage: (usage) => lastUsage = usage,
      );
      final validationError = validatePlan(items, entries);
      return {
        'connectionId': connection.id,
        'connectionName': connection.name,
        'directory': directory,
        'displayDirectory': displayFileServerPath(directory),
        'scannedCount': entries.length,
        'itemCount': items.length,
        'valid': validationError == null,
        'validationError': ?validationError,
        if (lastUsage != null)
          'usage': {
            'responses': lastUsage!.responses,
            'inputTokens': lastUsage!.inputTokens,
            'outputTokens': lastUsage!.outputTokens,
            'cachedTokens': lastUsage!.cachedTokens,
            'totalTokens': lastUsage!.inputTokens + lastUsage!.outputTokens,
          },
        'items': [for (final item in items) _serializeRenameItem(item)],
      };
    } finally {
      agent.close();
      tmdb.close();
      client.close();
    }
  }

  Future<Map<String, dynamic>> _validateRenamePlan(
    Map<String, dynamic> args,
  ) async {
    final connectionId = _optionalString(args, 'connection_id');
    final items = _parseRenameItems(args);
    return _withFileServer(connectionId, (client, connection) async {
      final normalizedItems = _normalizeItems(client, items);
      final directories = {
        for (final item in normalizedItems) item.parent,
        for (final item in normalizedItems)
          if (item.targetDirectory != null) item.targetDirectory!,
      };
      final existing = <FileServerEntry>[];
      for (final directory in directories) {
        try {
          existing.addAll(await client.list(directory));
        } catch (_) {
          if (await client.stat(directory) != null) rethrow;
        }
      }
      final error = validatePlan(normalizedItems, existing);
      return {
        'connectionId': connection.id,
        'connectionName': connection.name,
        'valid': error == null,
        'error': ?error,
        'itemCount': normalizedItems.length,
        'items': [
          for (final item in normalizedItems) _serializeRenameItem(item),
        ],
      };
    });
  }

  Future<Map<String, dynamic>> _executeRenamePlan(
    Map<String, dynamic> args,
  ) async {
    if (!backend.allowWrites()) {
      throw const McpToolException(
        'Write operations are disabled. Enable "Allow write operations" in Azusa Settings -> MCP to execute rename plans.',
      );
    }
    final connectionId = _optionalString(args, 'connection_id');
    final items = _parseRenameItems(args);
    return _withFileServer(connectionId, (client, connection) async {
      final normalizedItems = _normalizeItems(client, items);
      final server = HistoryServer(
        connectionId: connection.id,
        name: connection.name,
        protocol: connection.protocol,
      );
      Future<void> record(String message) {
        final timestamp = DateTime.now().toIso8601String().replaceFirst(
          'T',
          ' ',
        );
        return backend.appendHistory('$timestamp $message', server: server);
      }

      final result = await RenameExecutor(client).execute(
        normalizedItems,
        onStarting: (item) => record(
          '准备重命名 ${displayFileServerPath(item.source)} → ${displayFileServerPath(item.target)}',
        ),
        onCompleted: (item) => record(
          '完成重命名 ${displayFileServerPath(item.source)} → ${displayFileServerPath(item.target)}',
        ),
        onCreatingDirectory: (path) =>
            record('准备 mkdir ${displayFileServerPath(path)} '),
        onDirectoryCreated: (path) =>
            record('完成 mkdir ${displayFileServerPath(path)} '),
      );
      return {
        'connectionId': connection.id,
        'connectionName': connection.name,
        'success': result.error == null,
        if (result.error != null) 'error': result.error,
        'completedCount': result.completed.length,
        'completed': [
          for (final item in result.completed) _serializeRenameItem(item),
        ],
      };
    });
  }

  Future<T> _withFileServer<T>(
    String? connectionId,
    Future<T> Function(FileServerClient client, FileServerConnection connection)
    action,
  ) async {
    final (settings, connection) = await _resolveConnectionSettings(
      connectionId,
    );
    final client = backend.createFileServerClient(settings);
    try {
      return await action(client, connection);
    } finally {
      client.close();
    }
  }

  Future<T> _withTmdb<T>(
    NamingLanguage namingLanguage,
    Future<T> Function(TmdbClient tmdb) action,
  ) async {
    final settings = await backend.loadConnectionSettings();
    final tmdb = backend.createTmdbClient(settings, namingLanguage);
    try {
      return await action(tmdb);
    } finally {
      tmdb.close();
    }
  }

  Future<(ConnectionSettings, FileServerConnection)>
  _resolveConnectionSettings(String? connectionId) async {
    final settings = await backend.loadConnectionSettings();
    if (connectionId == null || connectionId.isEmpty) {
      final active = settings.fileServerConnection;
      if (active == null) {
        throw const McpToolException(
          'No active file server configured in Azusa.',
        );
      }
      return (settings, active);
    }
    final connections = await backend.listFileServers();
    final matched = connections
        .where((connection) => connection.id == connectionId)
        .firstOrNull;
    if (matched == null) {
      throw McpToolException('File server connection not found: $connectionId');
    }
    final withPassword = await backend.resolveFileServerWithPassword(matched);
    return (
      settings.copyWith(fileServerConnection: withPassword),
      withPassword,
    );
  }

  String _resolveDirectoryPath(FileServerClient client, String? rawPath) {
    if (rawPath == null || rawPath.trim().isEmpty) return client.root;
    final trimmed = rawPath.trim();
    final withTrailingSlash = trimmed.endsWith('/') ? trimmed : '$trimmed/';
    return client.normalize(withTrailingSlash);
  }

  List<RenameItem> _parseRenameItems(Map<String, dynamic> args) {
    final raw = args['items'];
    if (raw is! List || raw.isEmpty) {
      throw const McpToolException('Parameter "items" must be a non-empty array.');
    }
    final result = <RenameItem>[];
    for (final entry in raw) {
      if (entry is! Map<String, dynamic>) {
        throw const McpToolException('Each item in "items" must be an object.');
      }
      final source = _requireString(entry, 'source');
      final targetName = _requireString(entry, 'targetName');
      result.add(
        RenameItem(
          source: source,
          targetName: targetName,
          targetDirectory: _optionalString(entry, 'targetDirectory'),
          scope: _optionalString(entry, 'scope'),
          destinationScope: _optionalString(entry, 'destinationScope'),
          fingerprint: _optionalString(entry, 'fingerprint'),
          versionToken: _optionalString(entry, 'versionToken'),
        ),
      );
    }
    return result;
  }

  List<RenameItem> _normalizeItems(
    FileServerClient client,
    List<RenameItem> items,
  ) {
    String? normalizeDir(String? dir) {
      if (dir == null || dir.isEmpty) return null;
      return client.normalize(dir.endsWith('/') ? dir : '$dir/');
    }

    return [
      for (final item in items)
        RenameItem(
          source: client.normalize(item.source),
          targetName: item.targetName,
          targetDirectory: normalizeDir(item.targetDirectory),
          scope: normalizeDir(item.scope),
          destinationScope: normalizeDir(item.destinationScope),
          fingerprint: item.fingerprint,
          versionToken: item.versionToken,
        ),
    ];
  }

  NamingLanguage _resolveNamingLanguage(Object? value) {
    if (value is String && value.trim().isNotEmpty) {
      return NamingLanguage.fromCode(value.trim());
    }
    return backend.loadAppSettings().namingLanguage;
  }

  Map<String, dynamic> _serializeConnection(
    FileServerConnection connection, {
    required String? activeId,
  }) {
    String? root;
    try {
      root = backend.fileServerFactory.root(connection);
    } catch (_) {}
    return {
      'id': connection.id,
      'name': connection.name,
      'protocol': connection.protocol,
      'isActive': connection.id == activeId,
      'root': ?root,
      if (connection is WebDavConnection) 'endpoint': connection.url,
      if (connection is SmbConnection) 'endpoint': connection.displayAddress,
    };
  }

  Map<String, dynamic> _serializeEntry(FileServerEntry entry) => {
    'path': entry.path,
    'displayPath': displayFileServerPath(entry.path),
    'name': entry.name,
    'directory': entry.directory,
    if (!entry.directory) 'isVideo': RenameAgent.isVideo(entry),
    if (entry.size != null) 'size': entry.size,
    if (entry.modified != null) 'modified': entry.modified,
    if (entry.fingerprint != null) 'fingerprint': entry.fingerprint,
    if (entry.versionToken != null) 'versionToken': entry.versionToken,
  };

  Map<String, dynamic> _serializeRenameItem(RenameItem item) => {
    'source': item.source,
    'displaySource': displayFileServerPath(item.source),
    'target': item.target,
    'displayTarget': displayFileServerPath(item.target),
    'targetName': item.targetName,
    if (item.targetDirectory != null) 'targetDirectory': item.targetDirectory,
    if (item.scope != null) 'scope': item.scope,
    if (item.destinationScope != null) 'destinationScope': item.destinationScope,
    if (item.fingerprint != null) 'fingerprint': item.fingerprint,
    if (item.versionToken != null) 'versionToken': item.versionToken,
    if (item.reason.isNotEmpty) 'reason': item.reason,
    if (item.tmdbId != null) 'tmdbId': item.tmdbId,
    if (item.tmdbMediaType != null) 'tmdbMediaType': item.tmdbMediaType!.name,
    if (item.mediaTitle != null) 'mediaTitle': item.mediaTitle,
    if (item.mediaYear != null) 'mediaYear': item.mediaYear,
    if (item.seasonNumber != null) 'seasonNumber': item.seasonNumber,
    if (item.episodeNumber != null) 'episodeNumber': item.episodeNumber,
  };

  String _requireString(Map<String, dynamic> args, String key) {
    final value = args[key];
    if (value is! String || value.trim().isEmpty) {
      throw McpToolException('Parameter "$key" must be a non-empty string.');
    }
    return value.trim();
  }

  String? _optionalString(Map<String, dynamic> args, String key) {
    final value = args[key];
    if (value == null) return null;
    if (value is! String) {
      throw McpToolException('Parameter "$key" must be a string.');
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  bool? _optionalBool(Map<String, dynamic> args, String key) {
    final value = args[key];
    if (value == null) return null;
    if (value is! bool) {
      throw McpToolException('Parameter "$key" must be a boolean.');
    }
    return value;
  }

  int _requireInt(Map<String, dynamic> args, String key) {
    final value = _optionalInt(args, key);
    if (value == null) {
      throw McpToolException('Parameter "$key" must be an integer.');
    }
    return value;
  }

  int? _optionalInt(Map<String, dynamic> args, String key) {
    final value = args[key];
    if (value == null) return null;
    if (value is int) return value;
    throw McpToolException('Parameter "$key" must be an integer.');
  }
}

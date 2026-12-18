import 'package:azusa/app/app.dart';
import 'package:azusa/app/router.dart';
import 'package:azusa/app/shell.dart';
import 'package:azusa/core/settings/settings.dart';
import 'package:azusa/core/window/desktop_window.dart';
import 'package:azusa/features/organizer/connections/connection_settings.dart';
import 'package:azusa/features/organizer/connections/file_server_connections.dart';
import 'package:azusa/features/organizer/connections/webdav_connections.dart';
import 'package:azusa/features/organizer/dav/directory_favorites.dart';
import 'package:azusa/features/organizer/file_server/file_server.dart';
import 'package:azusa/features/organizer/file_server/file_server_factory.dart';
import 'package:azusa/features/organizer/organizer_page.dart';
import 'package:azusa/features/organizer/organizer_state.dart';
import 'package:azusa/features/organizer/startup_connection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (macOS, glassSupported) in [
    (true, true),
    (true, false),
    (false, false),
  ]) {
    testWidgets('window chrome with macOS=$macOS and glass=$glassSupported', (
      tester,
    ) async {
      final window = _TestWindow(macOS: macOS);
      final router = GoRouter(
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (_, _, shell) => AppShell(shell: shell),
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(path: '/', builder: (_, _) => const SizedBox()),
                ],
              ),
            ],
          ),
        ],
      );
      addTearDown(window.dispose);
      addTearDown(router.dispose);
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            desktopWindowProvider.overrideWithValue(window),
            initialSettingsProvider.overrideWithValue(
              const AppSettings(themeMode: ThemeMode.light),
            ),
            routerProvider.overrideWithValue(router),
            settingsRepositoryProvider.overrideWithValue(_TestSettings()),
            startupConnectionProvider.overrideWith((_) async {}),
          ],
          child: const StarterApp(),
        ),
      );
      await tester.pumpAndSettle();

      final titleBar = find.byKey(const ValueKey('window-title-bar'));
      final sidebar = find.byType(FSidebar);
      Finder background(Color color) => find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == color,
      );

      void expectChrome(Brightness brightness, {required bool translucent}) {
        final colors = FTheme.of(tester.element(sidebar)).colors;
        expect(colors.brightness, brightness);
        final chrome = translucent
            ? colors.muted.withValues(alpha: 0.12)
            : colors.muted;
        expect(
          find.ancestor(of: titleBar, matching: background(chrome)),
          findsOneWidget,
        );
        expect(
          find.ancestor(of: sidebar, matching: background(chrome)),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(FScaffold),
            matching: background(colors.background),
          ),
          findsOneWidget,
        );
      }

      expectChrome(Brightness.light, translucent: false);
      if (glassSupported) {
        window.confirmNativeGlass();
        await tester.pumpAndSettle();
        expectChrome(Brightness.light, translucent: true);
      }

      await tester.tap(find.byKey(const ValueKey('theme-toggle')));
      await tester.pumpAndSettle();
      expectChrome(Brightness.dark, translucent: glassSupported);
      expect(
        window.appearances,
        macOS ? [Brightness.light, Brightness.dark] : [],
      );

      window.enterFullScreen();
      await tester.pumpAndSettle();
      expect(titleBar, findsNothing);
      expect(
        find.ancestor(
          of: sidebar,
          matching: background(FTheme.of(tester.element(sidebar)).colors.muted),
        ),
        findsOneWidget,
      );
    });
  }

  for (final (width, platform, nativeWindow) in [
    (1280.0, TargetPlatform.linux, true),
    (424.0, TargetPlatform.linux, true),
    (320.0, TargetPlatform.android, false),
    (386.0, TargetPlatform.android, false),
  ]) {
    testWidgets(
      'organizer puts switcher in header and path in toolbar at $width',
      (tester) async {
        final wide = width >= 600;
        final viewport = Size(width, 800);
        final organizer = await _mountOrganizer(
          tester,
          viewport,
          nativeWindow: nativeWindow,
        );
        final header = find.byWidgetPredicate((widget) => widget is FHeader);
        final toolbar = find.byKey(const ValueKey('nas-browser-toolbar'));
        final switcher = find.byKey(const ValueKey('webdav-switcher-trigger'));
        final breadcrumb = find.byKey(const ValueKey('directory-breadcrumb'));
        final current = find.byKey(const ValueKey('directory-current-crumb'));
        final sort = find.byKey(const ValueKey('directory-sort'));
        final actions = find.byKey(
          ValueKey(wide ? 'nas-connection-toggle' : 'nas-browser-actions'),
        );

        expect(find.byType(AppShell), findsOneWidget);
        expect(find.byType(OrganizerPage), findsOneWidget);
        expect(find.descendant(of: header, matching: switcher), findsOneWidget);
        expect(find.descendant(of: toolbar, matching: switcher), findsNothing);
        expect(find.descendant(of: header, matching: breadcrumb), findsNothing);
        expect(
          find.descendant(of: toolbar, matching: breadcrumb),
          findsOneWidget,
        );
        expect(find.descendant(of: toolbar, matching: sort), findsOneWidget);
        expect(find.descendant(of: toolbar, matching: actions), findsOneWidget);
        expect(
          find.descendant(of: switcher, matching: find.text(_nas.name)),
          findsOneWidget,
        );
        expect(tester.widget<Text>(current).data, _currentDirectoryName);
        expect(tester.getSize(current).width, greaterThan(0));

        final switcherRect = tester.getRect(switcher);
        final trailingInset = tester.getRect(header).right - switcherRect.right;
        expect(trailingInset, inInclusiveRange(0, 32));
        final breadcrumbRect = tester.getRect(breadcrumb);
        final sortRect = tester.getRect(sort);
        expect(breadcrumbRect.right, lessThanOrEqualTo(sortRect.left));
        expect(breadcrumbRect.center.dy, closeTo(sortRect.center.dy, 0.5));
        final actionsRect = tester.getRect(actions);
        expect(sortRect.right, lessThanOrEqualTo(actionsRect.left));
        expect(sortRect.center.dy, closeTo(actionsRect.center.dy, 0.5));
        final leadingInset = breadcrumbRect.left - tester.getRect(toolbar).left;
        expect(leadingInset, inInclusiveRange(0, 24));
        final titleBar = find.byKey(const ValueKey('window-title-bar'));
        final toggle = find.byKey(const ValueKey('theme-toggle'));
        final headerToggle = find.descendant(of: header, matching: toggle);
        expect(titleBar, nativeWindow ? findsOneWidget : findsNothing);
        expect(headerToggle, nativeWindow ? findsNothing : findsOneWidget);
        if (!nativeWindow) {
          expect(
            tester.getRect(toggle).right,
            lessThanOrEqualTo(switcherRect.left),
          );
        }

        if (wide) {
          await tester.tap(switcher);
          await tester.pumpAndSettle();
          final popover = find.byKey(
            const ValueKey('webdav-switcher-popover-border'),
          );
          final menuRect = tester.getRect(popover);
          expect(menuRect.left, greaterThanOrEqualTo(0));
          expect(menuRect.right, lessThanOrEqualTo(viewport.width));
          expect(menuRect.top, greaterThanOrEqualTo(switcherRect.bottom));
          expect(menuRect.bottom, lessThanOrEqualTo(viewport.height));
          expect(menuRect.right, closeTo(switcherRect.right, 1));
          await tester.tapAt(const Offset(20, 300));
          await tester.pumpAndSettle();
          expect(popover, findsNothing);
        }

        final ancestors = find.byKey(const ValueKey('directory-ancestors'));
        final season = find.byKey(
          const ValueKey('directory-ancestor-$_ancestor'),
        );
        await tester.tap(ancestors);
        await tester.pumpAndSettle();
        expect(season.hitTestable(), findsOneWidget);

        organizer.setExecuting(true);
        await tester.pump();
        expect(tester.widget<FButton>(switcher).onPress, isNull);
        expect(tester.widget<FItem>(season).onPress, isNull);
        organizer.setExecuting(false);
        await tester.pumpAndSettle();

        await tester.tap(season);
        await tester.pumpAndSettle();
        expect(organizer.listed, [_ancestor]);
        expect(tester.widget<Text>(current).data, 'Season 3');
        expect(season, findsNothing);
        expect(tester.takeException(), isNull);
      },
      variant: TargetPlatformVariant({platform}),
    );
  }

  for (final width in [480.0, 1280.0]) {
    testWidgets(
      'disconnected organizer centers connect action without toolbar or bottom bar at $width',
      (tester) async {
        final organizer = await _mountOrganizer(
          tester,
          Size(width, 800),
          nativeWindow: true,
          initialDirectory: '',
        );

        final emptyState = find.byKey(const ValueKey('nas-empty-state'));
        final connect = find.byKey(const ValueKey('nas-connection-toggle'));

        expect(emptyState, findsOneWidget);
        expect(find.byKey(const ValueKey('nas-browser')), findsNothing);
        expect(find.byType(FCard), findsNothing);
        expect(
          find.descendant(of: emptyState, matching: connect),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('nas-browser-toolbar')), findsNothing);
        expect(
          find.byKey(const ValueKey('organizer-bottom-actions')),
          findsNothing,
        );
        expect(find.byType(FTextField), findsNothing);

        await tester.tap(connect);
        await tester.pumpAndSettle();

        expect(organizer.listed, [_root]);
        expect(
          find.byKey(const ValueKey('nas-browser-toolbar')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('organizer-bottom-actions')),
          findsOneWidget,
        );
      },
      variant: TargetPlatformVariant({TargetPlatform.linux}),
    );
  }
}

const _nas = WebDavConnection(
  id: 'archive',
  name: 'Family media archive on the upstairs storage server',
  url: 'https://nas.test/dav/',
);
const _root = '/dav/';
const _ancestor = '${_root}Television/Documentaries/Season%203/';
const _directory =
    '${_ancestor}Restored%20originals%20with%20production%20notes/';
const _currentDirectoryName = 'Restored originals with production notes';

Future<_HeaderOrganizer> _mountOrganizer(
  WidgetTester tester,
  Size size, {
  required bool nativeWindow,
  String initialDirectory = _directory,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);

  final window = _TestWindow(macOS: false, available: nativeWindow);
  addTearDown(window.dispose);
  final router = GoRouter(
    initialLocation: '/organize',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/assistant', builder: (_, _) => const SizedBox()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/organize',
                builder: (_, _) => const OrganizerPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  final organizer = _HeaderOrganizer(initialDirectory: initialDirectory);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        routerProvider.overrideWithValue(router),
        desktopWindowProvider.overrideWithValue(window),
        initialSettingsProvider.overrideWithValue(
          const AppSettings(themeMode: ThemeMode.light, language: 'en'),
        ),
        settingsRepositoryProvider.overrideWithValue(_TestSettings()),
        startupConnectionProvider.overrideWith((_) async {}),
        organizerProvider.overrideWith(() => organizer),
        connectionSettingsProvider.overrideWith(_HeaderConnections.new),
        fileServerConnectionsProvider.overrideWith((_) async => [_nas]),
        fileServerClientProvider.overrideWithValue(
          (_) => _HeaderFileServer(organizer.listed),
        ),
        directoryFavoritesProvider.overrideWith((_, _) async => []),
      ],
      child: const StarterApp(),
    ),
  );
  await tester.pumpAndSettle();
  return organizer;
}

class _HeaderOrganizer extends OrganizerController {
  _HeaderOrganizer({this.initialDirectory = _directory});

  final String initialDirectory;
  final listed = <String>[];

  @override
  OrganizerState build() => OrganizerState(directory: initialDirectory);

  void setExecuting(bool executing) =>
      state = state.copyWith(executing: executing);
}

class _HeaderConnections extends ConnectionSettingsController {
  @override
  Future<ConnectionSettings> build() async =>
      const ConnectionSettings(fileServerConnection: _nas);
}

class _HeaderFileServer extends FileServerClient {
  _HeaderFileServer(this.listed);

  final List<String> listed;

  @override
  String get root => _root;

  @override
  String normalize(String path) => path;

  @override
  Future<List<FileServerEntry>> list(String path) async {
    listed.add(path);
    return [];
  }

  @override
  void close() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestWindow extends DesktopWindowController {
  _TestWindow({required this.macOS, this.available = true});

  final appearances = <Brightness>[];
  @override
  final bool macOS;
  @override
  bool nativeGlass = false;
  @override
  final bool available;
  @override
  bool fullScreen = false;
  @override
  bool get focused => true;
  @override
  bool get maximized => false;

  void confirmNativeGlass() {
    nativeGlass = true;
    notifyListeners();
  }

  void enterFullScreen() {
    fullScreen = true;
    notifyListeners();
  }

  @override
  Future<void> updateAppearance(Brightness brightness) async {
    if (macOS) appearances.add(brightness);
  }

  @override
  Future<void> initialize() async {}
  @override
  Future<void> drag() async {}
  @override
  Future<void> minimize() async {}
  @override
  Future<void> toggleMaximize() async {}
  @override
  Future<void> close() async {}
}

class _TestSettings implements SettingsRepository {
  @override
  Future<AppSettings> load() async => const AppSettings();
  @override
  Future<void> save(AppSettings settings) async {}
}

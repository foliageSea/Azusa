import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

import '../core/settings/settings.dart';
import '../core/window/desktop_window.dart';
import '../features/mcp/mcp_service.dart';
import '../features/organizer/startup_connection.dart';
import '../l10n/generated/app_localizations.dart';
import 'router.dart';
import 'text_scaler.dart';
import 'theme.dart';
import 'window_appearance.dart';

class StarterApp extends ConsumerWidget {
  const StarterApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(startupConnectionProvider);
    ref.watch(mcpServerProvider);
    final settings = ref.watch(settingsProvider);
    final window = ref.watch(desktopWindowProvider);
    final (:light, :dark) = ref.watch(appThemesProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...FLocalizations.localizationsDelegates,
      ],
      themeMode: settings.themeMode,
      theme: light.toApproximateMaterialTheme(),
      darkTheme: dark.toApproximateMaterialTheme(),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: AppTextScaler(
            MediaQuery.textScalerOf(context),
            resolveFontScale(
              settings.fontScale,
              MediaQuery.devicePixelRatioOf(context),
            ),
          ),
        ),
        child: FTheme(
          data: Theme.brightnessOf(context) == Brightness.dark ? dark : light,
          child: WindowAppearance(
            controller: window,
            brightness: resolveBrightness(
              settings.themeMode,
              MediaQuery.platformBrightnessOf(context),
            ),
            child: FToaster(child: FTooltipGroup(child: child!)),
          ),
        ),
      ),
    );
  }
}

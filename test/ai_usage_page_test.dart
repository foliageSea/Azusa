import 'package:azusa/app/theme.dart';
import 'package:azusa/core/settings/settings.dart';
import 'package:azusa/features/organizer/ai/ai_usage.dart';
import 'package:azusa/features/organizer/ai/ai_usage_history.dart';
import 'package:azusa/features/organizer/ai/ai_usage_page.dart';
import 'package:azusa/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';

void main() {
  testWidgets('lazy-loads paginated analysis records while scrolling', (
    tester,
  ) async {
    final baseTime = DateTime.utc(2026, 11, 19, 17, 0, 0);
    final records = List.generate(
      45,
      (index) => AiUsageRecord(
        startedAt: baseTime.subtract(Duration(minutes: index)),
        model: 'gpt-6-luna',
        directory: '/media/show-${index.toString().padLeft(2, '0')}/',
        succeeded: true,
        estimatedCost: 0.001,
        usage: const AiUsage(
          inputTokens: 1000,
          outputTokens: 100,
          cachedTokens: 0,
          modelTime: Duration(seconds: 2),
          responses: 1,
          missingUsage: false,
        ),
      ),
    );

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(480, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [aiUsageHistoryProvider.overrideWith((_) async => records)],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          builder: (context, child) => FTheme(
            data: createAppTheme(
              const AppSettings(),
              brightness: Brightness.dark,
              touch: false,
            ),
            child: child!,
          ),
          home: const AiUsagePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    SliverList recordSliver() => tester.widget<SliverList>(
      find.byKey(const ValueKey('usage-record-list'), skipOffstage: false),
    );

    expect(recordSliver().delegate.estimatedChildCount, 20);
    expect(find.text('/media/show-25/'), findsNothing);

    final searchFinder = find.byKey(
      const ValueKey('usage-directory-search'),
      skipOffstage: false,
    );
    final sortFinder = find.byKey(
      const ValueKey('usage-sort-select'),
      skipOffstage: false,
    );
    await tester.ensureVisible(searchFinder);
    await tester.pumpAndSettle();
    final searchRect = tester.getRect(searchFinder);
    final sortRect = tester.getRect(sortFinder);
    expect(searchRect.right, lessThanOrEqualTo(sortRect.left));
    expect(searchRect.center.dy, closeTo(sortRect.center.dy, 1));

    final scrollView = find.byKey(const ValueKey('usage-scroll-content'));
    final scrollable = tester.state<ScrollableState>(
      find.descendant(of: scrollView, matching: find.byType(Scrollable)).first,
    );

    // Scroll to the bottom of the first page to trigger lazy loading page 2.
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(recordSliver().delegate.estimatedChildCount, 40);

    // Scroll to the bottom of page 2 to trigger lazy loading the remaining 5.
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(recordSliver().delegate.estimatedChildCount, 45);
    expect(find.byKey(const ValueKey('usage-load-more')), findsNothing);

    // Scroll to the end to confirm the final lazily built record is rendered.
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.text('/media/show-44/'), findsOneWidget);
  });
}

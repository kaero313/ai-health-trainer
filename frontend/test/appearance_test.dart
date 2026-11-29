// 화면 모드 저장(app_theme_mode.dart)과 선택 카드(appearance_card.dart), 세그먼트 템플릿 테스트.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/design_system/app_theme_mode.dart';
import 'package:frontend/features/settings/presentation/appearance_card.dart';
import 'package:frontend/shared/design_system/design_system.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/design_system_host.dart';

void main() {
  group('theme mode storage', () {
    test('parses saved values and falls back to system', () {
      expect(parseThemeMode('dark'), ThemeMode.dark);
      expect(parseThemeMode('light'), ThemeMode.light);
      expect(parseThemeMode('system'), ThemeMode.system);
      expect(parseThemeMode(null), ThemeMode.system);
      expect(parseThemeMode('sepia'), ThemeMode.system);
    });

    test('loads the saved mode and saves a new one', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        kThemeModeStorageKey: 'light',
      });
      expect(await loadSavedThemeMode(), ThemeMode.light);

      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          initialThemeModeProvider.overrideWithValue(ThemeMode.light),
        ],
      );
      addTearDown(container.dispose);
      expect(container.read(appThemeModeProvider), ThemeMode.light);
      await container
          .read(appThemeModeProvider.notifier)
          .select(ThemeMode.dark);
      expect(container.read(appThemeModeProvider), ThemeMode.dark);
      expect(await loadSavedThemeMode(), ThemeMode.dark);
    });

    test('defaults to system when nothing is saved', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      expect(await loadSavedThemeMode(), ThemeMode.system);
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(appThemeModeProvider), ThemeMode.system);
    });
  });

  testWidgetsInBothModes('segmented control is 48 tall and marks the choice', (
    WidgetTester tester,
    Brightness b,
  ) async {
    useViewport(tester, const Size(390, 300));
    final SemanticsHandle handle = tester.ensureSemantics();
    String selected = 'all';
    await pumpHost(
      tester,
      designSystemHost(
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) =>
                  AppSegmentedControl<String>(
                    segments: const <AppSegment<String>>[
                      AppSegment<String>(value: 'all', label: '전체'),
                      AppSegment<String>(value: 'diet', label: '식단'),
                      AppSegment<String>(value: 'exercise', label: '운동'),
                    ],
                    selected: selected,
                    onChanged: (String v) => setState(() => selected = v),
                  ),
            ),
          ),
        ),
        brightness: b,
      ),
    );
    final ShadColorScheme cs = colorsFor(b);
    expect(
      tester.getSize(find.byType(AppSegmentedControl<String>)).height,
      AppSegmentedControl.height,
    );
    expect(tester.widget<Text>(find.text('전체')).style?.color, cs.foreground);
    expect(
      tester.widget<Text>(find.text('식단')).style?.color,
      cs.mutedForeground,
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('전체')),
      matchesSemantics(
        label: '전체',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.text('운동'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(selected, 'exercise');
    expect(tester.widget<Text>(find.text('운동')).style?.color, cs.foreground);
    handle.dispose();
  });

  testWidgetsInBothModes('appearance card switches and saves the mode', (
    WidgetTester tester,
    Brightness b,
  ) async {
    useViewport(tester, const Size(390, 400));
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await pumpHost(
      tester,
      designSystemHost(
        const Scaffold(
          body: Padding(padding: EdgeInsets.all(20), child: AppearanceCard()),
        ),
        brightness: b,
      ),
    );
    expect(find.text('화면 모드'), findsOneWidget);
    expect(find.text('시스템'), findsOneWidget);
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(AppearanceCard)),
    );
    expect(container.read(appThemeModeProvider), ThemeMode.system);
    await tester.tap(find.text('라이트'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(container.read(appThemeModeProvider), ThemeMode.light);
    await tester.runAsync(() async {
      expect(await loadSavedThemeMode(), ThemeMode.light);
    });
  });
}

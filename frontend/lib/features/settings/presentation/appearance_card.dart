// 화면 모드 선택 카드 (docs/DESIGN_SYSTEM.md §18, §19-10). 프로필(통계) 화면의 Appearance 영역에 둔다.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/design_system/app_theme_mode.dart';
import '../../../shared/design_system/app_card.dart';
import '../../../shared/design_system/app_segmented_control.dart';

class AppearanceCard extends ConsumerWidget {
  const AppearanceCard({super.key});

  static const List<AppSegment<ThemeMode>> segments = <AppSegment<ThemeMode>>[
    AppSegment<ThemeMode>(
      value: ThemeMode.system,
      label: '시스템',
      icon: LucideIcons.monitorSmartphone,
    ),
    AppSegment<ThemeMode>(
      value: ThemeMode.light,
      label: '라이트',
      icon: LucideIcons.sun,
    ),
    AppSegment<ThemeMode>(
      value: ThemeMode.dark,
      label: '다크',
      icon: LucideIcons.moon,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode mode = ref.watch(appThemeModeProvider);
    return AppCard(
      title: '화면 모드',
      children: <Widget>[
        AppSegmentedControl<ThemeMode>(
          segments: segments,
          selected: mode,
          onChanged: (ThemeMode next) =>
              ref.read(appThemeModeProvider.notifier).select(next),
        ),
      ],
    );
  }
}

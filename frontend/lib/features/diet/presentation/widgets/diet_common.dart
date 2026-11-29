// 식단 화면들이 함께 쓰는 작은 표시 위젯과 도우미(docs/DESIGN_SYSTEM.md §4-2, §12-3, §14).
// 색은 ShadTheme 토큰, 글꼴은 AppTextStyles만 쓴다.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_shad_theme.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/app_tokens.dart';
import '../../../../shared/design_system/design_system.dart';

/// 상세 화면 뒤로가기. 옛 NeoTopBar와 같이 돌아갈 곳이 없으면 홈으로 간다.
void dietDetailBack(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/dashboard');
  }
}

String dietMealLabel(String mealType) {
  return switch (mealType) {
    'breakfast' => '아침',
    'lunch' => '점심',
    'dinner' => '저녁',
    'snack' => '간식',
    _ => mealType,
  };
}

/// 식사 종류 아이콘. 색 없이 muted 타일 안에 둔다(§14).
IconData dietMealIcon(String mealType) {
  return switch (mealType) {
    'breakfast' => LucideIcons.sunrise,
    'lunch' => LucideIcons.sun,
    'dinner' => LucideIcons.moon,
    _ => LucideIcons.cookie,
  };
}

/// "680" numMedium + " / 2,000 kcal" body muted. 목표가 없으면 " kcal"만 붙인다.
class KcalOfTarget extends StatelessWidget {
  const KcalOfTarget({super.key, required this.value, this.target});

  final num value;
  final num? target;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    final num? t = target;
    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          TextSpan(
            text: formatNumber(value),
            style: AppTextStyles.numMedium.copyWith(color: cs.foreground),
          ),
          TextSpan(
            text: t == null || t <= 0 ? ' kcal' : ' / ${formatNumber(t)} kcal',
            style: AppTextStyles.body.copyWith(color: cs.mutedForeground),
          ),
        ],
      ),
    );
  }
}

/// 한 끼·한 음식의 열량과 매크로 한 줄: "680 kcal" + 매크로 범례 점 3개.
/// 점만 시리즈 색이고 글자는 foreground다(§12-3). 좁으면 다음 줄로 넘어간다.
class MacroSummaryLine extends StatelessWidget {
  const MacroSummaryLine({
    super.key,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  final num calories;
  final num protein;
  final num carbs;
  final num fat;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    String grams(num v) => '${formatNumber(v, decimals: _decimals(v))}g';
    return Wrap(
      spacing: AppSpace.s12,
      runSpacing: AppSpace.s8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(
          '${formatNumber(calories, decimals: _decimals(calories))} kcal',
          style: AppTextStyles.numSmall.copyWith(color: cs.foreground),
        ),
        AppLegendDot(color: cs.chartProtein, label: '단백질 ${grams(protein)}'),
        AppLegendDot(color: cs.chartCarbs, label: '탄수화물 ${grams(carbs)}'),
        AppLegendDot(color: cs.chartFat, label: '지방 ${grams(fat)}'),
      ],
    );
  }

  /// 소수점이 있는 값만 한 자리까지 보인다(옛 화면과 같은 표기).
  static int _decimals(num v) => v == v.roundToDouble() ? 0 : 1;
}

/// 카드 밖 한 줄 오류: circle-x 16 + bodySmall error(§10, §13-1).
class DietErrorLine extends StatelessWidget {
  const DietErrorLine({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            // bodySmall 행간 18에서 아이콘 16을 가운데로
            padding: const EdgeInsets.only(top: 1),
            child: Icon(LucideIcons.circleX, size: 16, color: cs.error),
          ),
          const SizedBox(width: AppSpace.s4),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySmall.copyWith(color: cs.error),
            ),
          ),
        ],
      ),
    );
  }
}

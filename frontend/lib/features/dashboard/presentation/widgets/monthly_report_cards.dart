// 월간 리포트 카드 (docs/DESIGN_SYSTEM.md §9, §12). 핵심 수치를 차트 위 텍스트로 먼저 보인다.
// 값은 화면(MonthlyReportScreen)이 API 응답에서 골라 넘기고, 카드는 그리기만 한다.
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_shad_theme.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/app_tokens.dart';
import '../../../../shared/design_system/design_system.dart';
import 'monthly_bar_chart.dart';
import 'monthly_chart_style.dart';

/// 이번 달 기록: 식단 기록 일수, 운동 기록 일수, 총 세트.
class MonthlyActivityCard extends StatelessWidget {
  const MonthlyActivityCard({
    super.key,
    required this.nutritionDays,
    required this.exerciseDays,
    required this.totalSets,
  });

  final int nutritionDays;
  final int exerciseDays;
  final int totalSets;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      title: '이번 달 기록',
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: MonthlyStat(
                label: '식단 기록',
                value: '$nutritionDays',
                unit: '일',
              ),
            ),
            const SizedBox(width: AppSpace.s12),
            Expanded(
              child: MonthlyStat(
                label: '운동 기록',
                value: '$exerciseDays',
                unit: '일',
              ),
            ),
            const SizedBox(width: AppSpace.s12),
            Expanded(
              child: MonthlyStat(
                label: '총 세트',
                value: formatNumber(totalSets),
                unit: '세트',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 카드 안 작은 수치: [dotColor](범례 점, 선택) + caption 라벨, 아래 numMedium 값 + body 단위.
class MonthlyStat extends StatelessWidget {
  const MonthlyStat({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    this.dotColor,
  });

  final String label;
  final String value;
  final String unit;

  /// 영양소처럼 차트 시리즈를 가리킬 때 라벨 앞 점 색. 글자에는 쓰지 않는다.
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    final TextStyle labelStyle = AppTextStyles.caption.copyWith(
      color: cs.mutedForeground,
    );
    return Semantics(
      label: '$label $value$unit',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (dotColor == null)
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: labelStyle,
            )
          else
            AppLegendDot(color: dotColor!, label: label),
          const SizedBox(height: AppSpace.s4),
          // 좁은 폭·큰 글자에서는 숫자와 단위를 함께 줄인다.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Text(
                  value,
                  style: AppTextStyles.numMedium.copyWith(
                    color: cs.cardForeground,
                  ),
                ),
                const SizedBox(width: AppSpace.s4),
                Text(
                  unit,
                  style: AppTextStyles.body.copyWith(color: cs.mutedForeground),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 차트 자리 빈 상태: 아이콘 24 + muted 문구("식단 기록 없음"). 상태색을 쓰지 않는다(§13-1).
class MonthlyChartEmpty extends StatelessWidget {
  const MonthlyChartEmpty({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(LucideIcons.chartNoAxesColumn, size: 24, color: cs.mutedForeground),
          const SizedBox(height: AppSpace.s8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: cs.mutedForeground),
          ),
        ],
      ),
    );
  }
}

/// 일별 섭취 열량: 기록한 날 평균(numMedium) + 일별 막대(chartKcal).
class MonthlyCaloriesCard extends StatelessWidget {
  const MonthlyCaloriesCard({
    super.key,
    required this.averageKcal,
    required this.points,
    required this.totalDays,
    required this.month,
  });

  /// 기록이 없으면 null.
  final double? averageKcal;
  final List<MonthlyPoint> points;
  final int totalDays;
  final int month;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    final double? average = averageKcal;
    return AppCard(
      title: '일별 섭취 열량',
      children: <Widget>[
        if (points.isEmpty || average == null)
          const MonthlyChartEmpty(label: '식단 기록 없음')
        else ...<Widget>[
          // backend 평균은 기록한 날 수로 나눈 값이다.
          MonthlyStat(
            label: '기록한 날 평균',
            value: formatMetricValue(average),
            unit: 'kcal',
          ),
          MonthlyBarChart(
            points: points,
            totalDays: totalDays,
            month: month,
            color: cs.chartKcal,
            unit: 'kcal',
            semanticLabel: '일별 섭취 열량, ${points.length}일 기록',
          ),
        ],
      ],
    );
  }
}

// 월간 리포트 추이 카드: 영양소 추이, 체중 변화 (docs/DESIGN_SYSTEM.md §12).
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_shad_theme.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/app_tokens.dart';
import '../../../../shared/design_system/design_system.dart';
import 'monthly_chart_style.dart';
import 'monthly_line_chart.dart';
import 'monthly_report_cards.dart';

/// 영양소 추이: 기록한 날 평균 3개(범례 겸 요약) + 단백질·탄수화물·지방 선 3개(같은 g 축).
class MonthlyNutrientCard extends StatelessWidget {
  const MonthlyNutrientCard({
    super.key,
    required this.averages,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.totalDays,
    required this.month,
  });

  /// 기록한 날 평균 (단백질, 탄수화물, 지방) g. 기록이 없으면 null.
  final ({double protein, double carbs, double fat})? averages;
  final List<MonthlyPoint> protein;
  final List<MonthlyPoint> carbs;
  final List<MonthlyPoint> fat;
  final int totalDays;
  final int month;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    final ({double protein, double carbs, double fat})? avg = averages;
    if (avg == null) {
      return const AppCard(
        title: '영양소 추이',
        children: <Widget>[MonthlyChartEmpty(label: '영양소 기록 없음')],
      );
    }
    return AppCard(
      title: '영양소 추이',
      children: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '기록한 날 평균',
              style: AppTextStyles.caption.copyWith(color: cs.mutedForeground),
            ),
            const SizedBox(height: AppSpace.s8),
            // 점이 선 색을 가리키므로 차트 범례를 겸한다(§12-3 범례).
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: MonthlyStat(
                    label: '단백질',
                    value: formatMetricValue(avg.protein),
                    unit: 'g',
                    dotColor: cs.chartProtein,
                  ),
                ),
                const SizedBox(width: AppSpace.s12),
                Expanded(
                  child: MonthlyStat(
                    label: '탄수화물',
                    value: formatMetricValue(avg.carbs),
                    unit: 'g',
                    dotColor: cs.chartCarbs,
                  ),
                ),
                const SizedBox(width: AppSpace.s12),
                Expanded(
                  child: MonthlyStat(
                    label: '지방',
                    value: formatMetricValue(avg.fat),
                    unit: 'g',
                    dotColor: cs.chartFat,
                  ),
                ),
              ],
            ),
          ],
        ),
        MonthlyLineChart(
          series: <MonthlySeries>[
            MonthlySeries(label: '단백질', color: cs.chartProtein, points: protein),
            MonthlySeries(label: '탄수화물', color: cs.chartCarbs, points: carbs),
            MonthlySeries(label: '지방', color: cs.chartFat, points: fat),
          ],
          totalDays: totalDays,
          month: month,
          unit: 'g',
          startAtZero: true,
          showLegend: false,
          semanticLabel: '영양소 추이, 단백질·탄수화물·지방 ${protein.length}일 기록',
        ),
      ],
    );
  }
}

/// 체중 변화: 마지막 기록(numLarge) + 이달 첫 기록 대비 중립 배지 + 단일 시리즈 추이(chartKcal).
class MonthlyWeightCard extends StatelessWidget {
  const MonthlyWeightCard({
    super.key,
    required this.points,
    required this.totalDays,
    required this.month,
  });

  /// 날짜 오름차순 체중 기록.
  final List<MonthlyPoint> points;
  final int totalDays;
  final int month;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    if (points.isEmpty) {
      return const AppCard(
        title: '체중 변화',
        children: <Widget>[MonthlyChartEmpty(label: '체중 기록 없음')],
      );
    }
    final MonthlyPoint last = points.last;
    final double change = points.length < 2
        ? 0
        : double.parse((last.value - points.first.value).toStringAsFixed(1));
    final String changeText = formatNumber(change.abs(), decimals: 1);
    final String lastLabel = monthDayLabel(month, last.day);
    return AppCard(
      title: '체중 변화',
      // 목표 방향을 판단하지 않으므로 상태색이 아닌 중립 배지다(§21-2).
      trailing: change == 0
          ? null
          : AppBadge.neutral(
              icon: change < 0
                  ? LucideIcons.trendingDown
                  : LucideIcons.trendingUp,
              label: '${changeText}kg',
              semanticLabel:
                  '이달 첫 기록 대비 ${changeText}kg ${change < 0 ? '감소' : '증가'}',
            ),
      children: <Widget>[
        Semantics(
          label: '$lastLabel 기록 ${formatMetricValue(last.value)}kg',
          excludeSemantics: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: <Widget>[
                  Text(
                    formatMetricValue(last.value),
                    style: AppTextStyles.numLarge.copyWith(
                      color: cs.cardForeground,
                    ),
                  ),
                  const SizedBox(width: AppSpace.s4),
                  Text(
                    'kg',
                    style: AppTextStyles.body.copyWith(
                      color: cs.mutedForeground,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.s4),
              Text(
                '$lastLabel 기록',
                style: AppTextStyles.caption.copyWith(
                  color: cs.mutedForeground,
                ),
              ),
            ],
          ),
        ),
        MonthlyLineChart(
          series: <MonthlySeries>[
            MonthlySeries(label: '체중', color: cs.chartKcal, points: points),
          ],
          totalDays: totalDays,
          month: month,
          unit: 'kg',
          semanticLabel: _chartSemantics(),
        ),
      ],
    );
  }

  String _chartSemantics() {
    if (points.length < 2) return '체중 추이';
    final MonthlyPoint first = points.first;
    final MonthlyPoint last = points.last;
    return '체중 추이, ${monthDayLabel(month, first.day)} '
        '${formatMetricValue(first.value)}kg에서 '
        '${monthDayLabel(month, last.day)} ${formatMetricValue(last.value)}kg';
  }
}

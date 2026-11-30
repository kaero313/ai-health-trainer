// 월간 일별 막대 차트 (docs/DESIGN_SYSTEM.md §12, dataviz 막대 규칙).
// 단일 시리즈, 1일~말일 칸마다 막대 1개. 막대 끝 반경 4, 막대 사이 2, y축은 0부터.
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_tokens.dart';
import '../../../../shared/design_system/design_system.dart';
import 'monthly_chart_style.dart';

class MonthlyBarChart extends StatelessWidget {
  const MonthlyBarChart({
    super.key,
    required this.points,
    required this.totalDays,
    required this.month,
    required this.color,
    this.unit = '',
    this.semanticLabel,
  });

  /// 막대 사이 간격(dataviz: 이웃한 면 사이 2).
  static const double barGap = 2;

  /// 막대 끝 반경(dataviz: 데이터 끝 4, 기준선 쪽은 각지게).
  static const double barRadius = 4;

  final List<MonthlyPoint> points;
  final int totalDays;
  final int month;

  /// 데이터 대상 색(일별 열량은 chartKcal).
  final Color color;

  /// 툴팁 값 뒤 단위(예: "kcal").
  final String unit;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    final double textScale = MediaQuery.textScalerOf(context).scale(1);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SizedBox(
        height: MonthlyChartStyle.height,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            // 칸 폭 = 그림 영역 / 날짜 수. 막대는 칸에서 간격 2를 뺀 폭이다.
            final double plotWidth =
                constraints.maxWidth -
                MonthlyChartStyle.leftAxisWidth * textScale;
            final double barWidth = math.max(
              plotWidth / totalDays - barGap,
              1,
            );
            return BarChart(
              _data(cs, textScale, barWidth),
              duration: Duration.zero,
            );
          },
        ),
      ),
    );
  }

  BarChartData _data(ShadColorScheme cs, double textScale, double barWidth) {
    final Map<int, double> byDay = <int, double>{
      for (final MonthlyPoint p in points) p.day: p.value,
    };
    final double maxValue = points.isEmpty
        ? 0
        : points.map((MonthlyPoint p) => p.value).reduce(math.max);
    final MonthlyAxis scale = MonthlyAxis.zeroBased(math.max(maxValue, 1));
    return BarChartData(
      // 칸마다 막대 양옆에 1씩 남아 이웃 막대 사이가 2가 된다.
      alignment: BarChartAlignment.spaceAround,
      minY: 0,
      maxY: scale.max,
      borderData: FlBorderData(show: false),
      gridData: monthlyGrid(cs, scale),
      titlesData: monthlyTitles(
        cs: cs,
        textScale: textScale,
        scale: scale,
        totalDays: totalDays,
        month: month,
        yLabel: (double v) => formatCompactAxis(v, scale),
      ),
      barTouchData: BarTouchData(
        // 막대가 낮아도 칸 전체(위아래 전체, 좌우는 간격 절반까지)를 누를 수 있게 한다.
        allowTouchBarBackDraw: true,
        touchExtraThreshold: const EdgeInsets.symmetric(
          horizontal: barGap / 2,
        ),
        touchTooltipData: BarTouchTooltipData(
          getTooltipColor: (BarChartGroupData _) => cs.popover,
          tooltipBorder: BorderSide(color: cs.border),
          tooltipRoundedRadius: AppRadii.md,
          tooltipPadding: monthlyTooltipPadding,
          tooltipMargin: AppSpace.s8,
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipItem:
              (
                BarChartGroupData group,
                int groupIndex,
                BarChartRodData rod,
                int rodIndex,
              ) {
                // 기록이 없는 날은 툴팁을 띄우지 않는다.
                final double? value = byDay[group.x];
                if (value == null) return null;
                final String suffix = unit.isEmpty ? '' : ' $unit';
                return BarTooltipItem(
                  '${monthDayLabel(month, group.x)} · '
                  '${formatNumber(value.round())}$suffix',
                  monthlyTooltipStyle(cs),
                );
              },
        ),
      ),
      barGroups: <BarChartGroupData>[
        for (int day = 1; day <= totalDays; day++)
          BarChartGroupData(
            x: day,
            barRods: <BarChartRodData>[
              BarChartRodData(
                toY: byDay[day] ?? 0,
                color: color,
                width: barWidth,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(barRadius),
                ),
                // 보이지 않는 칸 높이: 누르는 영역에만 쓴다.
                backDrawRodData: BackgroundBarChartRodData(
                  show: false,
                  toY: scale.max,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

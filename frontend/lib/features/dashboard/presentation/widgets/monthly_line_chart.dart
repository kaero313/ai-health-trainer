// 월간 추이 선 차트 (docs/DESIGN_SYSTEM.md §12-3). 체중·영양소 추이에 쓴다.
// TrendLineChart와 같은 선·격자·축·툴팁 값이지만 x축이 그 달의 날짜(1~말일)다.
// TrendLineChart는 값을 순번 간격으로 놓아 띄엄띄엄 기록한 달의 날짜 간격이 사라진다.
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_tokens.dart';
import '../../../../shared/design_system/design_system.dart';
import 'monthly_chart_style.dart';

@immutable
class MonthlySeries {
  const MonthlySeries({
    required this.label,
    required this.color,
    required this.points,
  });

  final String label;

  /// 데이터 대상 색(chartProtein 등). 선과 점에만 쓴다.
  final Color color;

  /// 날짜 오름차순.
  final List<MonthlyPoint> points;
}

class MonthlyLineChart extends StatelessWidget {
  const MonthlyLineChart({
    super.key,
    required this.series,
    required this.totalDays,
    required this.month,
    this.unit = '',
    this.startAtZero = false,
    this.showLegend = true,
    this.semanticLabel,
  });

  final List<MonthlySeries> series;
  final int totalDays;
  final int month;

  /// 툴팁 값 뒤 단위(예: "kg").
  final String unit;

  /// 영양소처럼 양을 비교하는 값은 y축을 0부터 둔다.
  final bool startAtZero;

  /// 시리즈가 2개 이상일 때 아래 범례. 카드가 범례 겸 요약을 따로 두면 끈다.
  final bool showLegend;
  final String? semanticLabel;

  int get _pointCount => series.fold<int>(
    0,
    (int n, MonthlySeries s) => math.max(n, s.points.length),
  );

  @override
  Widget build(BuildContext context) {
    // 기록이 2개 미만이면 선을 그리지 않는다(§12-3, §21-2).
    if (_pointCount < 2) return const MonthlySparseMessage();
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    final Widget chart = Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SizedBox(
        height: MonthlyChartStyle.height,
        child: LineChart(
          _data(cs, MediaQuery.textScalerOf(context).scale(1)),
          duration: Duration.zero,
        ),
      ),
    );
    if (!showLegend || series.length < 2) return chart;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        chart,
        const SizedBox(height: AppSpace.s12),
        Wrap(
          spacing: AppSpace.s12,
          runSpacing: AppSpace.s8,
          children: <Widget>[
            for (final MonthlySeries s in series)
              AppLegendDot(color: s.color, label: s.label),
          ],
        ),
      ],
    );
  }

  LineChartData _data(ShadColorScheme cs, double textScale) {
    final List<double> all = <double>[
      for (final MonthlySeries s in series)
        for (final MonthlyPoint p in s.points) p.value,
    ];
    final MonthlyAxis scale = startAtZero
        ? MonthlyAxis.zeroBased(math.max(all.reduce(math.max), 1))
        : MonthlyAxis.fit(all.reduce(math.min), all.reduce(math.max));
    return LineChartData(
      minX: 1,
      maxX: totalDays.toDouble(),
      minY: scale.min,
      maxY: scale.max,
      borderData: FlBorderData(show: false),
      gridData: monthlyGrid(cs, scale),
      titlesData: monthlyTitles(
        cs: cs,
        textScale: textScale,
        scale: scale,
        totalDays: totalDays,
        month: month,
        yLabel: scale.format,
      ),
      lineTouchData: LineTouchData(
        // 선택한 값: 1px 세로 기준선 + 지름 8 점 + 2px card 고리
        getTouchedSpotIndicator: (LineChartBarData bar, List<int> indexes) =>
            <TouchedSpotIndicatorData>[
              for (final int _ in indexes)
                TouchedSpotIndicatorData(
                  FlLine(color: cs.mutedForeground, strokeWidth: 1),
                  FlDotData(
                    getDotPainter:
                        (FlSpot _, double _, LineChartBarData _, int _) =>
                            FlDotCirclePainter(
                              radius: 4,
                              color: bar.color ?? cs.foreground,
                              strokeWidth: 2,
                              strokeColor: cs.card,
                            ),
                  ),
                ),
            ],
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (LineBarSpot _) => cs.popover,
          tooltipBorder: BorderSide(color: cs.border),
          tooltipRoundedRadius: AppRadii.md,
          tooltipPadding: monthlyTooltipPadding,
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipItems: (List<LineBarSpot> spots) => <LineTooltipItem>[
            for (final LineBarSpot s in spots)
              LineTooltipItem(_tooltipText(s), monthlyTooltipStyle(cs)),
          ],
        ),
      ),
      lineBarsData: <LineChartBarData>[
        for (final MonthlySeries s in series)
          _bar(s, cs, fill: series.length == 1),
      ],
    );
  }

  String _tooltipText(LineBarSpot spot) {
    final String name = series.length > 1
        ? '${series[spot.barIndex].label} '
        : '';
    final String suffix = unit.isEmpty ? '' : ' $unit';
    return '${monthDayLabel(month, spot.x.round())} · '
        '$name${formatMetricValue(spot.y)}$suffix';
  }

  LineChartBarData _bar(
    MonthlySeries s,
    ShadColorScheme cs, {
    required bool fill,
  }) {
    final double lastX = s.points.isEmpty ? -1 : s.points.last.day.toDouble();
    return LineChartBarData(
      spots: <FlSpot>[
        for (final MonthlyPoint p in s.points)
          FlSpot(p.day.toDouble(), p.value),
      ],
      isCurved: false,
      color: s.color,
      barWidth: 2,
      isStrokeCapRound: true,
      // 마지막 값만 지름 8 점 + 2px card 고리
      dotData: FlDotData(
        show: true,
        checkToShowDot: (FlSpot spot, LineChartBarData _) => spot.x == lastX,
        getDotPainter: (FlSpot _, double _, LineChartBarData _, int _) =>
            FlDotCirclePainter(
              radius: 4,
              color: s.color,
              strokeWidth: 2,
              strokeColor: cs.card,
            ),
      ),
      // 면 채우기는 단일 시리즈만 10%
      belowBarData: BarAreaData(
        show: fill,
        color: s.color.withValues(alpha: 0.1),
      ),
    );
  }
}

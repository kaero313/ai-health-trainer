// 월간 리포트 차트 공통 값 (docs/DESIGN_SYSTEM.md §12-3, §24 TrendLineChart와 같은 값).
// x축은 순번이 아니라 그 달의 날짜(1일~말일)다. 기록이 띄엄띄엄 있어도 날짜 간격이 그대로 보인다.
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_shad_theme.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/app_tokens.dart';
import '../../../../core/design_system/keep_all.dart';
import '../../../../shared/design_system/design_system.dart';

/// 그 달의 날짜(1~말일)와 값.
typedef MonthlyPoint = ({int day, double value});

abstract final class MonthlyChartStyle {
  /// 축 라벨 영역을 포함한 높이(TrendLineChart와 같다).
  static const double height = TrendLineChart.defaultHeight;
  static const double leftAxisWidth = TrendLineChart.leftAxisWidth;
  static const double bottomAxisHeight = TrendLineChart.bottomAxisHeight;
}

/// x축 라벨을 둘 날짜: 1·8·15·22·말일(§12-3 시작·끝 + 3~5개).
/// 말일과 너무 가까운 날짜는 라벨이 겹치므로 뺀다.
List<int> monthlyAxisDays(int totalDays) {
  return <int>[
    1,
    for (final int day in <int>[8, 15, 22])
      if (day < totalDays - 3) day,
    totalDays,
  ];
}

/// "11/4"
String monthDayLabel(int month, int day) => '$month/$day';

/// 소수가 있으면 한 자리, 없으면 정수로 쓴다. 천 단위 구분 기호를 붙인다.
String formatMetricValue(double value) =>
    formatNumber(value, decimals: value % 1 == 0 ? 0 : 1);

/// 월간 차트 y축 범위. 눈금 간격은 TrendScale과 같은 1·2·2.5·5×10ⁿ이다.
@immutable
class MonthlyAxis {
  const MonthlyAxis._(this.min, this.max, this.step, this._scale);

  /// 체중처럼 0과 먼 값: TrendScale 그대로(눈금 3개, 최소·중간·최대).
  factory MonthlyAxis.fit(double lo, double hi) {
    final TrendScale s = TrendScale.fit(lo, hi);
    return MonthlyAxis._(s.min, s.max, s.step, s);
  }

  /// 0부터 시작하는 양(열량·영양소): 눈금 3개와 4개 중 위쪽 빈 공간이 적은 쪽(§12-3 눈금 3~4개).
  /// 눈금 3개만 쓰면 최대 2,300kcal에 축이 4,000까지 올라가 막대가 절반 높이에 머문다.
  factory MonthlyAxis.zeroBased(double hi) {
    final TrendScale three = TrendScale.fit(0, hi);
    // 2칸이 hi의 2/3를 덮으면 3칸은 hi를 덮는다(최소가 0이므로).
    final TrendScale four = TrendScale.fit(0, hi * 2 / 3);
    final double fourMax = four.min + four.step * 3;
    if (four.min == 0 && fourMax < three.max) {
      return MonthlyAxis._(0, fourMax, four.step, four);
    }
    return MonthlyAxis._(three.min, three.max, three.step, three);
  }

  final double min;
  final double max;
  final double step;
  final TrendScale _scale;

  /// 눈금 간격에 맞춘 소수 자릿수로 쓴다.
  String format(double value) => _scale.format(value);
}

/// 열량 축처럼 큰 값은 "1.5k"로 줄여 y축 영역(40)에 들어가게 한다.
String formatCompactAxis(double value, MonthlyAxis axis) {
  if (value >= 1000) {
    return '${(value / 1000).toStringAsFixed(value >= 10000 ? 0 : 1)}k';
  }
  return axis.format(value);
}

/// 가로 격자만, 1px chartGrid 실선.
FlGridData monthlyGrid(ShadColorScheme cs, MonthlyAxis scale) => FlGridData(
  show: true,
  drawVerticalLine: false,
  horizontalInterval: scale.step,
  getDrawingHorizontalLine: (double _) =>
      FlLine(color: cs.chartGrid, strokeWidth: 1),
);

/// y축 눈금 3~4개, x축 [monthlyAxisDays]. 라벨은 numSmall mutedForeground.
FlTitlesData monthlyTitles({
  required ShadColorScheme cs,
  required double textScale,
  required MonthlyAxis scale,
  required int totalDays,
  required int month,
  required String Function(double value) yLabel,
}) {
  final TextStyle axis = AppTextStyles.numSmall.copyWith(
    color: cs.mutedForeground,
  );
  final List<int> days = monthlyAxisDays(totalDays);
  return FlTitlesData(
    topTitles: const AxisTitles(),
    rightTitles: const AxisTitles(),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: MonthlyChartStyle.leftAxisWidth * textScale,
        interval: scale.step,
        getTitlesWidget: (double value, TitleMeta meta) => SideTitleWidget(
          axisSide: meta.axisSide,
          space: AppSpace.s8,
          child: Text(
            yLabel(value),
            maxLines: 1,
            softWrap: false,
            style: axis,
          ),
        ),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: MonthlyChartStyle.bottomAxisHeight * textScale,
        interval: 1,
        getTitlesWidget: (double value, TitleMeta meta) {
          final int day = value.round();
          if ((value - day).abs() > 0.01 || !days.contains(day)) {
            return const SizedBox.shrink();
          }
          return SideTitleWidget(
            axisSide: meta.axisSide,
            space: AppSpace.s8,
            fitInside: SideTitleFitInsideData.fromTitleMeta(
              meta,
              distanceFromEdge: 0,
            ),
            child: Text(
              monthDayLabel(month, day),
              maxLines: 1,
              softWrap: false,
              style: axis,
            ),
          );
        },
      ),
    ),
  );
}

/// 툴팁 글자: popover 면 위 numSmall popoverForeground.
TextStyle monthlyTooltipStyle(ShadColorScheme cs) =>
    AppTextStyles.numSmall.copyWith(color: cs.popoverForeground);

/// 툴팁 여백 12/8(§24).
const EdgeInsets monthlyTooltipPadding = EdgeInsets.symmetric(
  horizontal: AppSpace.s12,
  vertical: AppSpace.s8,
);

/// 기록 2개 미만 안내(§12-3). TrendLineChart와 같은 문구와 여백이다.
class MonthlySparseMessage extends StatelessWidget {
  const MonthlySparseMessage({super.key});

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s12),
      child: Text(
        keepAll(TrendLineChart.sparseMessage),
        semanticsLabel: TrendLineChart.sparseMessage,
        style: AppTextStyles.bodySmall.copyWith(color: cs.mutedForeground),
      ),
    );
  }
}

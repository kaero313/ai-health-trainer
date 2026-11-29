// 통계 탭(프로필) 카드 (docs/DESIGN_SYSTEM.md §9, §12, §21-2).
// 값이 없으면 꾸미지 않고 "--"·"기록 없음"·"기기 미연결"을 muted로 보인다.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_shad_theme.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/app_tokens.dart';
import '../../../../shared/design_system/design_system.dart';

/// AI 개인화 기준: 목표·활동 배지 + 일일 열량·단백질 목표. 헤더 액션은 프로필 수정으로 간다.
class PersonalizationCard extends StatelessWidget {
  const PersonalizationCard({
    super.key,
    required this.data,
    required this.onEdit,
  });

  final Map<String, dynamic> data;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final String goal = profileGoalLabel(data['goal']?.toString());
    final String activity = profileActivityLabel(
      data['activity_level']?.toString(),
    );
    final double? calories = profileNumber(data['target_calories']);
    final double? protein = profileNumber(data['target_protein_g']);
    return AppCard(
      title: 'AI 개인화 기준',
      trailing: AppCardAction(label: '수정', onPressed: onEdit),
      children: <Widget>[
        Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.s8,
          children: <Widget>[
            AppBadge.neutral(label: '목표 · $goal'),
            AppBadge.neutral(label: '활동 · $activity'),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _TargetValue(
                label: '일일 열량 목표',
                value: calories == null ? null : formatNumber(calories),
                unit: 'kcal',
              ),
            ),
            const SizedBox(width: AppSpace.s16),
            Expanded(
              child: _TargetValue(
                label: '단백질 목표',
                value: protein == null
                    ? null
                    : formatNumber(protein, decimals: 1),
                unit: 'g',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TargetValue extends StatelessWidget {
  const _TargetValue({required this.label, required this.value, this.unit});

  final String label;
  final String? value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    final bool hasValue = value != null;
    return Semantics(
      label: hasValue ? '$label ${value!} $unit' : '$label 기록 없음',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: AppTextStyles.caption.copyWith(color: cs.mutedForeground),
          ),
          const SizedBox(height: AppSpace.s4),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: AppSpace.s4,
            children: <Widget>[
              Text(
                hasValue ? value! : '--',
                style: AppTextStyles.numMedium.copyWith(
                  color: hasValue ? cs.cardForeground : cs.mutedForeground,
                ),
              ),
              if (hasValue && unit != null)
                Text(
                  unit!,
                  style: AppTextStyles.body.copyWith(
                    color: cs.mutedForeground,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 이번 달 체중 기록 추이. 변화량은 목표 방향을 판단하지 않는 중립 배지다(§21-2).
class WeightTrendCard extends StatelessWidget {
  const WeightTrendCard({super.key, required this.weightAsync});

  final AsyncValue<List<Map<String, dynamic>>> weightAsync;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    final List<({DateTime date, double value})> points = profileWeightPoints(
      weightAsync.valueOrNull ?? const <Map<String, dynamic>>[],
    );
    final double? delta = points.length > 1
        ? points.last.value - points.first.value
        : null;
    final String deltaText = delta == null
        ? ''
        : formatNumber(delta.abs(), decimals: 1);
    final TextStyle mutedBody = AppTextStyles.body.copyWith(
      color: cs.mutedForeground,
    );
    return AppCard(
      title: '체중 추이',
      trailing: delta == null || deltaText == '0.0'
          ? null
          : AppBadge.neutral(
              icon: delta < 0
                  ? LucideIcons.trendingDown
                  : LucideIcons.trendingUp,
              label: '${deltaText}kg',
              semanticLabel:
                  '이번 달 ${deltaText}kg ${delta < 0 ? '감소' : '증가'}',
            ),
      children: <Widget>[
        Text(
          '이번 달에 저장된 체중 기록',
          style: AppTextStyles.caption.copyWith(color: cs.mutedForeground),
        ),
        if (weightAsync.isLoading)
          const SkeletonBlock(height: TrendLineChart.defaultHeight)
        else if (weightAsync.hasError)
          Text('체중 기록을 불러오지 못했습니다', style: mutedBody)
        else if (points.isEmpty)
          Text('기록 없음', style: mutedBody)
        else
          // 기록이 1개면 TrendLineChart가 "2개 이상 쌓이면" 안내를 대신 보인다(§12-3).
          TrendLineChart(
            series: <TrendSeries>[
              TrendSeries(
                label: '체중',
                color: cs.chartKcal,
                values: <double>[for (final p in points) p.value],
              ),
            ],
            xLabels: <String>[
              for (final p in points) '${p.date.month}/${p.date.day}',
            ],
            unit: 'kg',
            valueDecimals: 1,
            semanticLabel: points.length < 2
                ? null
                : '체중 추이, ${points.first.date.month}/${points.first.date.day} '
                      '${formatNumber(points.first.value, decimals: 1)}kg에서 '
                      '${points.last.date.month}/${points.last.date.day} '
                      '${formatNumber(points.last.value, decimals: 1)}kg',
          ),
      ],
    );
  }
}

/// 기록이 아직 없는 지표 묶음(활력 지표, 신체 구성). 값은 "기록 없음" muted다.
class UnrecordedListCard extends StatelessWidget {
  const UnrecordedListCard({
    super.key,
    required this.title,
    required this.labels,
  });

  final String title;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return AppListCard(
      title: title,
      rows: <Widget>[
        for (final String label in labels)
          ListRow(title: label, value: '기록 없음', valueMuted: true),
      ],
    );
  }
}

/// 연결 기기. 기기 정보 API가 없으므로 "기기 미연결"로만 보인다(§21-2).
class SyncDevicesCard extends StatelessWidget {
  const SyncDevicesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppListCard(
      rows: <Widget>[
        ListRow(
          icon: LucideIcons.watch,
          title: '연결 기기',
          value: '기기 미연결',
          valueMuted: true,
        ),
      ],
    );
  }
}

/// 체중 기록을 날짜순으로 정렬한 점 목록. 날짜나 값이 없는 기록은 뺀다.
List<({DateTime date, double value})> profileWeightPoints(
  List<Map<String, dynamic>> history,
) {
  final List<({DateTime date, double value})> entries = [];
  for (final Map<String, dynamic> item in history) {
    final DateTime? date = DateTime.tryParse(
      item['log_date']?.toString() ?? '',
    );
    final double? value = profileNumber(item['weight_kg']);
    if (date != null && value != null) {
      entries.add((date: date, value: value));
    }
  }
  entries.sort((a, b) => a.date.compareTo(b.date));
  return entries;
}

double? profileNumber(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value);
  }
  return null;
}

String profileGoalLabel(String? goal) {
  return switch (goal) {
    'bulk' => '근육 증가',
    'diet' => '체지방 감량',
    'maintain' => '현재 상태 유지',
    _ => '미설정',
  };
}

String profileActivityLabel(String? activity) {
  return switch (activity) {
    'sedentary' => '비활동적',
    'light' => '가벼운 활동',
    'moderate' => '보통 활동',
    'active' => '활동적',
    'very_active' => '매우 활동적',
    _ => '미설정',
  };
}

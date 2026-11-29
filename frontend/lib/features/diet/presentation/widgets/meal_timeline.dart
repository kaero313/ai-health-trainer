// 식사 타임라인(docs/DESIGN_SYSTEM.md §16 MealTimeline).
// 아침 → 점심 → 저녁 → 간식 순서로 List 카드 한 장에 행을 잇는다.
// 기록이 없는 끼니는 "기록 없음" 행이고, 누르면 그 끼니로 식단 추가를 연다.
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/app_tokens.dart';
import '../../../../shared/design_system/design_system.dart';
import 'diet_common.dart';

class MealTimeline extends StatelessWidget {
  const MealTimeline({
    super.key,
    required this.data,
    required this.onDelete,
    required this.onAddMeal,
  });

  static const List<String> mealOrder = <String>[
    'breakfast',
    'lunch',
    'dinner',
    'snack',
  ];

  /// GET /diet/logs 응답.
  final Map<String, dynamic> data;
  final Future<bool> Function(int logId) onDelete;
  final ValueChanged<String> onAddMeal;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (final String mealType in mealOrder) {
      final List<Map<String, dynamic>> logs = _readMealLogs(data, mealType);
      if (logs.isEmpty) {
        rows.add(
          ListRow(
            icon: dietMealIcon(mealType),
            title: '${dietMealLabel(mealType)} 기록 추가',
            value: '기록 없음',
            valueMuted: true,
            onTap: () => onAddMeal(mealType),
          ),
        );
      } else {
        for (final Map<String, dynamic> log in logs) {
          rows.add(
            _MealLogRow(log: log, mealType: mealType, onDelete: onDelete),
          );
        }
      }
    }
    return AppListCard(rows: rows);
  }
}

class _MealLogRow extends StatelessWidget {
  const _MealLogRow({
    required this.log,
    required this.mealType,
    required this.onDelete,
  });

  final Map<String, dynamic> log;
  final String mealType;
  final Future<bool> Function(int logId) onDelete;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    final int logId = _toInt(log['id']);
    final List<Map<String, dynamic>> items = _readLogItems(log);
    final String title = items.isEmpty
        ? dietMealLabel(mealType)
        : items
              .map(
                (Map<String, dynamic> item) =>
                    item['food_name']?.toString() ?? '음식',
              )
              .join(', ');
    double sum(String key) => items.fold<double>(
      0,
      (double total, Map<String, dynamic> item) => total + _toDouble(item[key]),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppListCard.inset,
        AppSpace.s12,
        AppSpace.s4,
        AppSpace.s12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppIconTile(icon: dietMealIcon(mealType)),
          const SizedBox(width: AppSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: AppTextStyles.bodyStrong.copyWith(
                    color: cs.cardForeground,
                  ),
                ),
                Text(
                  dietMealLabel(mealType),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: cs.mutedForeground,
                  ),
                ),
                const SizedBox(height: AppSpace.s8),
                MacroSummaryLine(
                  calories: sum('calories').round(),
                  protein: sum('protein_g').round(),
                  carbs: sum('carbs_g').round(),
                  fat: sum('fat_g').round(),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.s4),
          Semantics(
            label: '식단 기록 삭제',
            button: true,
            onTap: () => onDelete(logId),
            excludeSemantics: true,
            child: ShadIconButton.ghost(
              onPressed: () => onDelete(logId),
              iconSize: 20,
              foregroundColor: cs.mutedForeground,
              icon: const Icon(LucideIcons.trash2),
            ),
          ),
        ],
      ),
    );
  }
}

List<Map<String, dynamic>> _readMealLogs(
  Map<String, dynamic> data,
  String mealType,
) {
  final Object? meals = data['meals'];
  if (meals is! Map<String, dynamic>) {
    return <Map<String, dynamic>>[];
  }
  final List<dynamic> logs = meals[mealType] as List<dynamic>? ?? <dynamic>[];
  return logs.whereType<Map<String, dynamic>>().toList();
}

List<Map<String, dynamic>> _readLogItems(Map<String, dynamic> log) {
  final List<dynamic> items = log['items'] as List<dynamic>? ?? <dynamic>[];
  return items.whereType<Map<String, dynamic>>().toList();
}

int _toInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  if (value is String) {
    return int.tryParse(value) ?? 0;
  }
  return 0;
}

double _toDouble(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value) ?? 0;
  }
  return 0;
}

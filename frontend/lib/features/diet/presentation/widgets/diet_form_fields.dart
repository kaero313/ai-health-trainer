// 식단 추가 폼 전용 위젯(docs/DESIGN_SYSTEM.md §10 입력).
// 날짜 칸은 입력 칸과 같은 모양(높이 48, 반경 12, card 면, 1px input 테두리)이다.
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/app_tokens.dart';

/// 입력 칸 모양의 날짜 칸. 누르면 [onTap]으로 날짜 선택을 연다.
class DietDateField extends StatelessWidget {
  const DietDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          label,
          style: AppTextStyles.withWeight(
            AppTextStyles.bodySmall,
            FontWeight.w600,
          ).copyWith(color: cs.foreground),
        ),
        const SizedBox(height: AppSpace.s8),
        Semantics(
          button: true,
          label: '$label $value',
          hint: '날짜 선택',
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s12),
              decoration: BoxDecoration(
                color: cs.card,
                border: Border.all(color: cs.input),
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      value,
                      style: AppTextStyles.body.copyWith(color: cs.foreground),
                    ),
                  ),
                  const SizedBox(width: AppSpace.s8),
                  Icon(
                    LucideIcons.calendar,
                    size: 20,
                    color: cs.mutedForeground,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 작은 묶음 제목(caption muted) + 같은 폭으로 나란히 둔 칸들.
class DietFieldRow extends StatelessWidget {
  const DietFieldRow({super.key, required this.label, required this.fields});

  final String label;
  final List<Widget> fields;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: cs.mutedForeground),
        ),
        const SizedBox(height: AppSpace.s8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (int i = 0; i < fields.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: AppSpace.s8),
              Expanded(child: fields[i]),
            ],
          ],
        ),
      ],
    );
  }
}

/// 음식 DB 검색 결과. 입력 칸 바로 아래에 붙는 card 면 목록이고, 행을 누르면 고른다.
class FoodSuggestionList extends StatelessWidget {
  const FoodSuggestionList({
    super.key,
    required this.isLoading,
    required this.suggestions,
    required this.summaryOf,
    required this.categoryOf,
    required this.onSelected,
  });

  final bool isLoading;
  final List<Map<String, dynamic>> suggestions;

  /// 한 줄 영양 요약("100g · 165 kcal · …").
  final String Function(Map<String, dynamic> food) summaryOf;

  /// 분류 이름("단백질", "채소" …).
  final String Function(Map<String, dynamic> food) categoryOf;
  final ValueChanged<Map<String, dynamic>> onSelected;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.card,
        border: Border.all(color: cs.border),
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.md - 1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (isLoading)
              ShadProgress(
                minHeight: 2,
                color: cs.primary,
                semanticsLabel: '음식 검색 중',
              ),
            for (int i = 0; i < suggestions.length; i++) ...<Widget>[
              if (i > 0) Divider(height: 1, thickness: 1, color: cs.border),
              _SuggestionRow(
                name: suggestions[i]['name']?.toString() ?? '음식',
                summary: summaryOf(suggestions[i]),
                category: categoryOf(suggestions[i]),
                onTap: () => onSelected(suggestions[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SuggestionRow extends StatefulWidget {
  const _SuggestionRow({
    required this.name,
    required this.summary,
    required this.category,
    required this.onTap,
  });

  final String name;
  final String summary;
  final String category;
  final VoidCallback onTap;

  @override
  State<_SuggestionRow> createState() => _SuggestionRowState();
}

class _SuggestionRowState extends State<_SuggestionRow> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        // 눌림은 애니메이션 없이 즉시 accent 면(§23).
        child: ColoredBox(
          color: _pressed ? cs.accent : Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.s12,
              vertical: AppSpace.s8,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        widget.name,
                        style: AppTextStyles.bodyStrong.copyWith(
                          color: cs.cardForeground,
                        ),
                      ),
                      Text(
                        widget.summary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: cs.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s8),
                Text(
                  widget.category,
                  style: AppTextStyles.caption.copyWith(
                    color: cs.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

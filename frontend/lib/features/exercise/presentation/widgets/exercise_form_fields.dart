// 운동 입력 화면 칸 (docs/DESIGN_SYSTEM.md §10). 상태는 화면이 들고, 여기서는 그리기만 한다.
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/app_tokens.dart';
import '../../../../core/design_system/keep_all.dart';
import '../../../../shared/design_system/design_system.dart';

/// 입력 칸과 같은 모양의 날짜 칸. 누르면 [onPressed]로 날짜 선택을 연다(직접 입력은 막는다).
class ExerciseDateField extends StatefulWidget {
  const ExerciseDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onPressed,
  });

  final String label;

  /// 보이는 날짜 문자열(예: 2026-11-27).
  final String value;
  final VoidCallback onPressed;

  @override
  State<ExerciseDateField> createState() => _ExerciseDateFieldState();
}

class _ExerciseDateFieldState extends State<ExerciseDateField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );

  @override
  void didUpdateWidget(covariant ExerciseDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: '${widget.label} ${widget.value}',
      hint: '날짜 선택',
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: ShadInputFormField(
        controller: _controller,
        label: Text(widget.label),
        readOnly: true,
        onPressed: widget.onPressed,
        trailing: Icon(
          LucideIcons.calendar,
          size: 20,
          color: cs.mutedForeground,
        ),
      ),
    );
  }
}

/// 세트 한 줄: "n세트" + 삭제 버튼, 아래에 횟수(회)·중량(kg) 칸.
class SetInputRow extends StatelessWidget {
  const SetInputRow({
    super.key,
    required this.setNumber,
    required this.repsController,
    required this.weightController,
    required this.repsError,
    required this.weightError,
    required this.canRemove,
    required this.onRemove,
    required this.onRepsChanged,
    required this.onWeightChanged,
  });

  final int setNumber;
  final TextEditingController repsController;
  final TextEditingController weightController;
  final String? repsError;
  final String? weightError;

  /// 마지막 한 세트는 지울 수 없다.
  final bool canRemove;
  final VoidCallback onRemove;
  final ValueChanged<String> onRepsChanged;
  final ValueChanged<String> onWeightChanged;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                '$setNumber세트',
                style: AppTextStyles.bodyStrong.copyWith(
                  color: cs.cardForeground,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ),
            Semantics(
              label: '$setNumber세트 삭제',
              button: true,
              enabled: canRemove,
              onTap: canRemove ? onRemove : null,
              excludeSemantics: true,
              child: ShadIconButton.ghost(
                // onPressed가 null이어도 흐려지지 않으므로 enabled로 비활성을 표시한다(§8 투명도 0.5).
                enabled: canRemove,
                onPressed: canRemove ? onRemove : null,
                iconSize: 20,
                foregroundColor: cs.mutedForeground,
                icon: const Icon(LucideIcons.trash2),
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: AppTextField(
                controller: repsController,
                label: '횟수',
                placeholder: '예: 10',
                unit: '회',
                errorText: repsError == null ? null : keepAll(repsError!),
                keyboardType: TextInputType.number,
                onChanged: onRepsChanged,
              ),
            ),
            const SizedBox(width: AppSpace.s12),
            Expanded(
              child: AppTextField(
                controller: weightController,
                label: '중량',
                placeholder: '선택',
                unit: 'kg',
                errorText: weightError == null ? null : keepAll(weightError!),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: onWeightChanged,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 세트 입력 묶음 카드. 세트 사이는 1px border 구분선, 끝에 "세트 추가" Outline 버튼.
class SetInputCard extends StatelessWidget {
  const SetInputCard({super.key, required this.rows, required this.onAdd});

  final List<SetInputRow> rows;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return AppCard(
      children: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < rows.length; i++) ...<Widget>[
              if (i > 0) ...<Widget>[
                const SizedBox(height: AppSpace.s16),
                Divider(height: 1, thickness: 1, color: cs.border),
                const SizedBox(height: AppSpace.s8),
              ],
              rows[i],
            ],
          ],
        ),
        ShadButton.outline(
          width: double.infinity,
          onPressed: onAdd,
          leading: const Icon(LucideIcons.plus, size: 18),
          child: const Text('세트 추가'),
        ),
      ],
    );
  }
}

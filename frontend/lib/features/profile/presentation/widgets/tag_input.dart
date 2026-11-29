// 태그 입력 (docs/DESIGN_SYSTEM.md §10 TagInput, §16).
// 라벨이 보이는 입력 칸 + 칸 안 추가 버튼, 아래에 눌러서 지우는 배지 묶음.
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/app_tokens.dart';
import '../../../../shared/design_system/app_text_field.dart';

class TagInput extends StatelessWidget {
  const TagInput({
    super.key,
    required this.label,
    required this.controller,
    required this.tags,
    required this.onAdd,
    required this.onRemove,
    this.emptyLabel = '없음',
  });

  final String label;
  final TextEditingController controller;
  final List<String> tags;

  /// 입력 칸 값을 태그로 더한다. 빈 값·중복 처리는 호출부가 한다.
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;

  /// 태그가 없을 때 보이는 muted 문구.
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AppTextField(
          label: label,
          controller: controller,
          // 라벨이 항상 보이므로 placeholder를 두지 않는다. "[라벨] 추가"는 추가 버튼 이름이다.
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => onAdd(),
          action: AppTextFieldAction(
            icon: LucideIcons.plus,
            semanticLabel: '$label 추가',
            onPressed: onAdd,
          ),
        ),
        if (tags.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.s8),
            child: Text(
              emptyLabel,
              style: AppTextStyles.bodySmall.copyWith(
                color: cs.mutedForeground,
              ),
            ),
          )
        else
          // 배지 누르는 영역이 48이라 위아래로 12씩 넘친다. 줄 사이는 그 여백으로 생긴다.
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.s4),
            child: Wrap(
              spacing: AppSpace.s8,
              children: <Widget>[
                for (final String tag in tags)
                  _RemovableTag(label: tag, onRemove: () => onRemove(tag)),
              ],
            ),
          ),
      ],
    );
  }
}

/// secondary 면 배지(높이 24, 반경 full) + x 아이콘. 배지 전체가 삭제 버튼이고
/// 누르는 영역은 위아래로 넓혀 48이다.
class _RemovableTag extends StatelessWidget {
  const _RemovableTag({required this.label, required this.onRemove});

  static const double hitHeight = 48;

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: '$label 삭제',
      excludeSemantics: true,
      onTap: onRemove,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onRemove,
        child: SizedBox(
          height: hitHeight,
          // widthFactor 1: Wrap 안에서 가로로 늘어나지 않고 배지 폭만 차지한다.
          child: Center(
            widthFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: cs.secondary,
                borderRadius: BorderRadius.circular(AppRadii.full),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.s8,
                  AppSpace.s4,
                  AppSpace.s4,
                  AppSpace.s4,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: cs.secondaryForeground,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s4),
                    Icon(
                      LucideIcons.x,
                      size: 16,
                      color: cs.secondaryForeground,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

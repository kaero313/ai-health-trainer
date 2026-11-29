// 채팅 맥락 세그먼트 (docs/DESIGN_SYSTEM.md §11-3). muted 트랙 + 선택 항목 card 면.
// 선택을 시안으로 채우지 않는다. 각 항목의 누르는 영역은 트랙 높이 48 전체다.
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_motion.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/app_tokens.dart';

class ChatContextSegment extends StatelessWidget {
  const ChatContextSegment({
    super.key,
    required this.values,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  /// 트랙 높이 = 누르는 영역.
  static const double height = 48;

  /// 트랙 안쪽 여백. 선택 면은 높이 40이다.
  static const double inset = 4;

  /// 순서대로 보일 값.
  final List<String> values;

  /// 값 → 보이는 이름.
  final Map<String, String> labels;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: cs.muted,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        children: <Widget>[
          for (final String value in values)
            Expanded(
              child: _SegmentItem(
                label: labels[value] ?? value,
                selected: value == selected,
                onTap: () => onSelected(value),
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentItem extends StatelessWidget {
  const _SegmentItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    final bool animate = !MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(ChatContextSegment.inset),
          child: AnimatedContainer(
            duration: animate ? AppMotion.selection : Duration.zero,
            curve: AppMotion.standard,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? cs.card : cs.muted,
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall.copyWith(
                color: selected ? cs.foreground : cs.mutedForeground,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                fontVariations: <FontVariation>[
                  FontVariation.weight(selected ? 600 : 400),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

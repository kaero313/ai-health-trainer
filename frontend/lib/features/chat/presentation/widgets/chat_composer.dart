// 채팅 하단 고정 입력 (docs/DESIGN_SYSTEM.md §8, §10, §24 AppBottomActionBar와 같은 면).
// background 면 + 위 1px border, 입력 칸(1~4줄) + 전송 아이콘 버튼 48(라벨 "보내기").
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_tokens.dart';

class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.controller,
    required this.canSend,
    required this.onChanged,
    required this.onSend,
  });

  static const String placeholder = 'AI 코치에게 질문하세요';
  static const String sendLabel = '보내기';

  final TextEditingController controller;
  final bool canSend;
  final VoidCallback onChanged;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.s20,
        AppSpace.s12,
        AppSpace.s20,
        AppSpace.s12,
      ),
      decoration: BoxDecoration(
        color: cs.background,
        border: Border(top: BorderSide(color: cs.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: ShadInput(
              controller: controller,
              placeholder: const Text(placeholder),
              minLines: 1,
              maxLines: 4,
              onChanged: (_) => onChanged(),
              onSubmitted: (_) => onSend(),
            ),
          ),
          const SizedBox(width: AppSpace.s8),
          // 이 화면의 주 행동이라 Primary다. 보낼 수 없으면 비활성(투명도 0.5).
          Semantics(
            label: sendLabel,
            button: true,
            enabled: canSend,
            onTap: canSend ? onSend : null,
            excludeSemantics: true,
            child: ShadIconButton(
              // shadcn은 onPressed가 null이어도 enabled가 true면 활성 모양이다.
              enabled: canSend,
              onPressed: canSend ? onSend : null,
              iconSize: 20,
              icon: const Icon(LucideIcons.send),
            ),
          ),
        ],
      ),
    );
  }
}

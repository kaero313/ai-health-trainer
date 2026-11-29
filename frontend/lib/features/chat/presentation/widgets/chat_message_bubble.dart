// 채팅 말풍선 (docs/DESIGN_SYSTEM.md §7, §21-2, §23).
// 사용자: 오른쪽, secondary 면. AI: 왼쪽, card 면 + 1px border, 출처는 backend sources만.
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/app_tokens.dart';
import '../../../../core/design_system/keep_all.dart';
import '../../../../shared/design_system/design_system.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.isUser,
    required this.text,
    this.sources = const <String>[],
  });

  /// 말풍선 최대 폭(화면 폭 대비).
  static const double maxWidthFactor = 0.82;

  /// 말풍선 안에 보일 출처 수. 나머지는 "+N" 배지로 줄인다.
  static const int maxVisibleSources = 3;

  final bool isUser;
  final String text;

  /// backend가 검증한 출처. 비어 있으면 출처 영역을 그리지 않는다.
  final List<String> sources;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    final Color fg = isUser ? cs.secondaryForeground : cs.cardForeground;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * maxWidthFactor,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpace.s12),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.s16,
            vertical: AppSpace.s12,
          ),
          decoration: BoxDecoration(
            color: isUser ? cs.secondary : cs.card,
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: isUser ? null : Border.all(color: cs.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (!isUser) ...<Widget>[
                const ChatSpeakerLabel(),
                const SizedBox(height: AppSpace.s8),
              ],
              // 한글 문장이 단어 중간에서 줄바꿈되지 않게 한다. 낭독기는 원문을 읽는다.
              Text(
                keepAll(text),
                semanticsLabel: isUser ? '내 메시지, $text' : text,
                style: AppTextStyles.body.copyWith(color: fg),
              ),
              if (!isUser && sources.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpace.s12),
                SourceList(sources: sources, maxVisible: maxVisibleSources),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// AI 말풍선 머리: sparkles 16 + caption "AI 코치"(muted). 강조색을 쓰지 않는다.
class ChatSpeakerLabel extends StatelessWidget {
  const ChatSpeakerLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(LucideIcons.sparkles, size: 16, color: cs.mutedForeground),
        const SizedBox(width: AppSpace.s4),
        Text(
          'AI 코치',
          style: AppTextStyles.caption.copyWith(color: cs.mutedForeground),
        ),
      ],
    );
  }
}

/// 응답 대기: AI 말풍선 모양에 고정 문구만 둔다. 점 애니메이션 같은 장식은 쓰지 않는다(§23).
class ChatPendingBubble extends StatelessWidget {
  const ChatPendingBubble({super.key});

  static const String message = 'AI 코치가 근거를 검색하고 있습니다';

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpace.s12),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.s16,
          vertical: AppSpace.s12,
        ),
        decoration: BoxDecoration(
          color: cs.card,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: cs.border),
        ),
        child: Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const ChatSpeakerLabel(),
              const SizedBox(height: AppSpace.s8),
              Text(
                keepAll(message),
                semanticsLabel: message,
                style: AppTextStyles.bodySmall.copyWith(
                  color: cs.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

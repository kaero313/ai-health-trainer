// AI 운동 추천 화면 카드 (docs/DESIGN_SYSTEM.md §9, §13-2 AI 처리 중, §21-2).
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/app_tokens.dart';
import '../../../../core/design_system/keep_all.dart';
import '../../../../shared/design_system/design_system.dart';
import 'set_table.dart';

/// AI가 쓴 추천 요약. 여러 줄이 되므로 단어 단위로 줄을 바꾼다(§4-2).
class RecommendationSummaryCard extends StatelessWidget {
  const RecommendationSummaryCard({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return AppCard(
      title: 'AI 코치 분석',
      children: <Widget>[
        Text(
          keepAll(message),
          semanticsLabel: message,
          style: AppTextStyles.body.copyWith(color: cs.cardForeground),
        ),
      ],
    );
  }
}

/// 추천 운동 한 건: 이름 + 근육군 배지, 세트·횟수·중량, 추천 이유, "이 운동 기록하기"(Outline).
class SuggestedExerciseCard extends StatelessWidget {
  const SuggestedExerciseCard({
    super.key,
    required this.name,
    required this.muscleLabel,
    required this.sets,
    required this.reps,
    required this.weightKg,
    required this.reason,
    required this.onRecord,
  });

  final String name;

  /// 빈 문자열이면 배지를 숨긴다.
  final String muscleLabel;
  final int sets;
  final int reps;
  final double? weightKg;

  /// 빈 문자열이면 숨긴다.
  final String reason;
  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return AppCard(
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  keepAll(name),
                  semanticsLabel: name,
                  style: AppTextStyles.heading.copyWith(
                    color: cs.cardForeground,
                  ),
                ),
              ),
            ),
            if (muscleLabel.isNotEmpty) ...<Widget>[
              const SizedBox(width: AppSpace.s8),
              AppBadge.neutral(label: muscleLabel),
            ],
          ],
        ),
        SetPrescriptionRow(sets: sets, reps: reps, weightKg: weightKg),
        if (reason.isNotEmpty)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                // bodySmall 행간 18에서 아이콘 16을 가운데로
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                  LucideIcons.lightbulb,
                  size: 16,
                  color: cs.mutedForeground,
                ),
              ),
              const SizedBox(width: AppSpace.s4),
              Expanded(
                child: Text(
                  keepAll(reason),
                  semanticsLabel: reason,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: cs.mutedForeground,
                  ),
                ),
              ),
            ],
          ),
        ShadButton.outline(
          width: double.infinity,
          onPressed: onRecord,
          leading: const Icon(LucideIcons.plus, size: 18),
          child: const Text('이 운동 기록하기'),
        ),
      ],
    );
  }
}

/// AI 처리 중: 안내 한 줄 + 카드 모양 스켈레톤(§13-2). 반짝임 대신 투명도 펄스다.
class RecommendLoadingView extends StatelessWidget {
  const RecommendLoadingView({super.key});

  /// 필터 줄, 요약 카드, 추천 카드 2개.
  static const List<double> skeletonHeights = <double>[48, 148, 220, 220];

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'AI가 분석하고 있습니다',
          style: AppTextStyles.bodySmall.copyWith(color: cs.mutedForeground),
        ),
        for (final double height in skeletonHeights) ...<Widget>[
          const SizedBox(height: AppSpace.s12),
          SkeletonBlock(height: height),
        ],
      ],
    );
  }
}

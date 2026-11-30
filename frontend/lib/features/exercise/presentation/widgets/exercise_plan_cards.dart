// 플랜 탭 카드 (docs/DESIGN_SYSTEM.md §8, §9, §21-2). 데이터와 콜백만 받는다.
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/app_tokens.dart';
import '../../../../core/design_system/keep_all.dart';
import '../../../../shared/design_system/design_system.dart';
import 'set_table.dart';

/// 진행 중인 세션 안내. 실시간 세션 API가 없으므로 타이머·강도 같은 값을 꾸미지 않는다(§21-2).
class NoActiveSessionCard extends StatelessWidget {
  const NoActiveSessionCard({
    super.key,
    required this.recordedExerciseCount,
    required this.recordedSetCount,
    required this.onStart,
  });

  final int recordedExerciseCount;
  final int recordedSetCount;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return AppCard(
      title: '진행 중인 세션 없음',
      children: <Widget>[
        Text(
          keepAll('실시간 세션 데이터는 준비 중입니다.'),
          semanticsLabel: '실시간 세션 데이터는 준비 중입니다.',
          style: AppTextStyles.bodySmall.copyWith(color: cs.mutedForeground),
        ),
        if (recordedExerciseCount > 0)
          Wrap(
            spacing: AppSpace.s8,
            runSpacing: AppSpace.s8,
            children: <Widget>[
              AppBadge.neutral(label: '기록 $recordedExerciseCount개'),
              AppBadge.neutral(label: '총 $recordedSetCount세트'),
            ],
          ),
        ShadButton(
          width: double.infinity,
          onPressed: onStart,
          leading: const Icon(LucideIcons.plus, size: 18),
          child: const Text('운동 기록 시작'),
        ),
      ],
    );
  }
}

/// 운동 기록 카드 값.
@immutable
class ExerciseLogView {
  const ExerciseLogView({
    required this.id,
    required this.name,
    required this.muscleLabel,
    required this.memo,
    required this.sets,
  });

  /// 0 이하면 삭제할 수 없다.
  final int id;
  final String name;

  /// 빈 문자열이면 배지를 숨긴다.
  final String muscleLabel;
  final String memo;
  final List<SetTableRow> sets;
}

/// 기록된 운동 한 건: 이름 + 배지 + 삭제, 세트 표, 메모.
class ExerciseLogCard extends StatelessWidget {
  const ExerciseLogCard({
    super.key,
    required this.exercise,
    required this.onDelete,
  });

  final ExerciseLogView exercise;
  final Future<bool> Function(int logId) onDelete;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    final int logId = exercise.id;
    return AppCard(
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      keepAll(exercise.name),
                      semanticsLabel: exercise.name,
                      style: AppTextStyles.heading.copyWith(
                        color: cs.cardForeground,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.s8),
                  Wrap(
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.s8,
                    children: <Widget>[
                      if (exercise.muscleLabel.isNotEmpty)
                        AppBadge.neutral(label: exercise.muscleLabel),
                      AppBadge.outline(label: '${exercise.sets.length}세트'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.s8),
            // 카드 오른쪽 위 Ghost 아이콘 버튼(48, 누르는 영역 그대로).
            Semantics(
              label: '운동 기록 삭제',
              button: true,
              enabled: logId > 0,
              onTap: logId > 0 ? () => onDelete(logId) : null,
              excludeSemantics: true,
              child: ShadIconButton.ghost(
                enabled: logId > 0,
                onPressed: logId > 0 ? () => onDelete(logId) : null,
                iconSize: 20,
                foregroundColor: cs.mutedForeground,
                icon: const Icon(LucideIcons.trash2),
              ),
            ),
          ],
        ),
        if (exercise.sets.isEmpty)
          Text(
            '저장된 세트 정보가 없습니다.',
            style: AppTextStyles.bodySmall.copyWith(color: cs.mutedForeground),
          )
        else
          SetTable(rows: exercise.sets),
        if (exercise.memo.isNotEmpty)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                // bodySmall 행간 18에서 아이콘 16을 가운데로
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                  LucideIcons.notebookPen,
                  size: 16,
                  color: cs.mutedForeground,
                ),
              ),
              const SizedBox(width: AppSpace.s4),
              Expanded(
                child: Text(
                  exercise.memo,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: cs.mutedForeground,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// AI 루틴 추천 진입 카드. 모양은 AiCoachCard와 같고, 이 화면의 Primary가 세션 카드에 있어
/// 버튼만 Outline이다(§8 화면당 Primary 1개). 공통 템플릿 변형으로 올릴 후보다.
class ExerciseAiCoachCard extends StatelessWidget {
  const ExerciseAiCoachCard({super.key, required this.onRecommend});

  static const String description = '저장된 기록과 검증된 출처로 다음 루틴을 추천합니다.';

  final VoidCallback onRecommend;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return AppCard(
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const AppIconTile(icon: LucideIcons.sparkles),
            const SizedBox(width: AppSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      'AI 운동 코치',
                      style: AppTextStyles.heading.copyWith(
                        color: cs.cardForeground,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.s4),
                  Text(
                    keepAll(description),
                    semanticsLabel: description,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: cs.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        ShadButton.outline(
          width: double.infinity,
          onPressed: onRecommend,
          child: const Text('루틴 추천'),
        ),
      ],
    );
  }
}

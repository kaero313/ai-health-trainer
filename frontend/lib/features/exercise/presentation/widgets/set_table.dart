// 세트 기록 표와 추천 처방 줄 (docs/DESIGN_SYSTEM.md §4-2 tabular 숫자, §9 List 카드, §16 SetTable).
// 데이터만 받아 그린다. 숫자는 body 크기 Geist tabular, 단위와 빈 값은 mutedForeground다.
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/app_tokens.dart';

/// 세로로 줄 맞추는 숫자(§4-2). ListRow 값과 같은 모양이다.
const TextStyle _tabularBody = TextStyle(
  fontFamily: AppTextStyles.numberFamily,
  fontFamilyFallback: <String>[AppTextStyles.textFamily],
  fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
);

/// 80.0 → "80", 82.5 → "82.5" (옛 화면과 같은 표기).
String formatExerciseWeight(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(1);
}

@immutable
class SetTableRow {
  const SetTableRow({required this.setNumber, this.reps, this.weightKg});

  final int setNumber;

  /// null이면 "--"로 보인다.
  final int? reps;

  /// null이면 "미지정"으로 보인다.
  final double? weightKg;
}

/// 세트 · 횟수 · 중량 3열 표. 행 사이는 1px border 구분선이다(§7).
class SetTable extends StatelessWidget {
  const SetTable({super.key, required this.rows});

  final List<SetTableRow> rows;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    final TextStyle head = AppTextStyles.caption.copyWith(
      color: cs.mutedForeground,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ExcludeSemantics(
          child: Row(
            children: <Widget>[
              Expanded(child: Text('세트', style: head)),
              Expanded(
                child: Text('횟수', style: head, textAlign: TextAlign.center),
              ),
              Expanded(
                child: Text('중량', style: head, textAlign: TextAlign.end),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s4),
        for (int i = 0; i < rows.length; i++) ...<Widget>[
          if (i > 0) Divider(height: 1, thickness: 1, color: cs.border),
          _SetRow(row: rows[i]),
        ],
      ],
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({required this.row});

  final SetTableRow row;

  @override
  Widget build(BuildContext context) {
    final int? reps = row.reps;
    final double? weight = row.weightKg;
    final String repsText = reps == null ? '--' : '$reps회';
    final String weightText = weight == null
        ? '미지정'
        : '${formatExerciseWeight(weight)}kg';
    return Semantics(
      label: '${row.setNumber}세트, $repsText, 중량 $weightText',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s8),
        child: Row(
          children: <Widget>[
            Expanded(
              child: _NumberText(value: '${row.setNumber}'),
            ),
            Expanded(
              child: reps == null
                  ? const _MutedText('--', align: TextAlign.center)
                  : _NumberText(
                      value: '$reps',
                      unit: '회',
                      align: TextAlign.center,
                    ),
            ),
            Expanded(
              child: weight == null
                  ? const _MutedText('미지정', align: TextAlign.end)
                  : _NumberText(
                      value: formatExerciseWeight(weight),
                      unit: 'kg',
                      align: TextAlign.end,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 추천 운동의 세트 · 횟수 · 중량 한 줄. 라벨은 caption muted, 값은 tabular 숫자다.
class SetPrescriptionRow extends StatelessWidget {
  const SetPrescriptionRow({
    super.key,
    required this.sets,
    required this.reps,
    this.weightKg,
  });

  final int sets;
  final int reps;
  final double? weightKg;

  @override
  Widget build(BuildContext context) {
    final double? weight = weightKg;
    final String weightText = weight == null
        ? '미지정'
        : '${formatExerciseWeight(weight)}kg';
    return Semantics(
      label: '$sets세트, $reps회, 중량 $weightText',
      excludeSemantics: true,
      child: Row(
        children: <Widget>[
          Expanded(
            child: _LabeledValue(
              label: '세트',
              // 라벨이 이미 "세트"라 단위를 붙이지 않는다(세트 표 첫 열과 같다).
              value: _NumberText(value: '$sets'),
            ),
          ),
          Expanded(
            child: _LabeledValue(
              label: '횟수',
              value: _NumberText(value: '$reps', unit: '회'),
            ),
          ),
          Expanded(
            child: _LabeledValue(
              label: '중량',
              value: weight == null
                  ? const _MutedText('미지정')
                  : _NumberText(
                      value: formatExerciseWeight(weight),
                      unit: 'kg',
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledValue extends StatelessWidget {
  const _LabeledValue({required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: cs.mutedForeground),
        ),
        const SizedBox(height: AppSpace.s4),
        value,
      ],
    );
  }
}

/// 숫자(body tabular, foreground) + 4 간격 + 단위(bodySmall muted)를 한 줄로.
class _NumberText extends StatelessWidget {
  const _NumberText({
    required this.value,
    this.unit,
    this.align = TextAlign.start,
  });

  final String value;
  final String? unit;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    final Widget row = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <Widget>[
        Text(
          value,
          style: AppTextStyles.body
              .merge(_tabularBody)
              .copyWith(color: cs.cardForeground),
        ),
        if (unit != null) ...<Widget>[
          const SizedBox(width: AppSpace.s4),
          Text(
            unit!,
            style: AppTextStyles.bodySmall.copyWith(color: cs.mutedForeground),
          ),
        ],
      ],
    );
    return Align(
      alignment: switch (align) {
        TextAlign.center => Alignment.center,
        TextAlign.end || TextAlign.right => Alignment.centerRight,
        _ => Alignment.centerLeft,
      },
      child: row,
    );
  }
}

class _MutedText extends StatelessWidget {
  const _MutedText(this.text, {this.align = TextAlign.start});

  final String text;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    return Text(
      text,
      textAlign: align,
      style: AppTextStyles.body.copyWith(color: cs.mutedForeground),
    );
  }
}

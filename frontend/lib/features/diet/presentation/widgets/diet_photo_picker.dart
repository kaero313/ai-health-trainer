// 스캔 사진 선택 영역(docs/DESIGN_SYSTEM.md §16 PhotoPicker, §21-3 사진).
// 장식 사진 없이 muted 블록으로 자리를 보이고, 고른 음식 사진은 반경 12 + 1px border로
// 덮개·글 없이 그대로 보인다.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/app_tokens.dart';
import '../../../../core/design_system/keep_all.dart';
import '../../../../shared/design_system/design_system.dart';

class DietPhotoPicker extends StatelessWidget {
  const DietPhotoPicker({
    super.key,
    required this.imageBytes,
    required this.imageName,
    required this.isAnalyzing,
    required this.pickIsPrimary,
    required this.onCamera,
    required this.onGallery,
  });

  static const double areaHeight = 200;
  static const double previewHeight = 240;
  static const String emptyTitle = '음식 사진을 선택하세요';
  static const String analyzingText = '음식과 영양 정보를 분석하고 있습니다.';

  final Uint8List? imageBytes;
  final String? imageName;
  final bool isAnalyzing;

  /// 카메라가 화면의 Primary인지. 분석 결과의 저장 버튼이 보이면 false다(화면당 Primary 1개).
  final bool pickIsPrimary;
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    final Uint8List? bytes = imageBytes;
    return AppCard(
      emphasis: true,
      children: <Widget>[
        if (bytes == null)
          _EmptyArea(cs: cs)
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _Preview(bytes: bytes, name: imageName, cs: cs),
              if (imageName != null) ...<Widget>[
                const SizedBox(height: AppSpace.s8),
                Text(
                  imageName!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: cs.mutedForeground,
                  ),
                ),
              ],
            ],
          ),
        if (isAnalyzing)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ShadProgress(color: cs.primary, semanticsLabel: '분석 중'),
              const SizedBox(height: AppSpace.s8),
              Text(
                keepAll(analyzingText),
                semanticsLabel: analyzingText,
                style: AppTextStyles.bodySmall.copyWith(
                  color: cs.mutedForeground,
                ),
              ),
            ],
          )
        else
          // 나란히 둘 때는 Outline + Primary이고 Primary가 오른쪽이다(§8).
          Row(
            children: <Widget>[
              Expanded(
                child: ShadButton.outline(
                  width: double.infinity,
                  leading: const Icon(LucideIcons.images, size: 18),
                  onPressed: onGallery,
                  child: const Text('갤러리'),
                ),
              ),
              const SizedBox(width: AppSpace.s8),
              Expanded(
                child: pickIsPrimary
                    ? ShadButton(
                        width: double.infinity,
                        leading: const Icon(LucideIcons.camera, size: 18),
                        onPressed: onCamera,
                        child: const Text('카메라'),
                      )
                    : ShadButton.outline(
                        width: double.infinity,
                        leading: const Icon(LucideIcons.camera, size: 18),
                        onPressed: onCamera,
                        child: const Text('카메라'),
                      ),
              ),
            ],
          ),
      ],
    );
  }
}

class _EmptyArea extends StatelessWidget {
  const _EmptyArea({required this.cs});

  final ShadColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: DietPhotoPicker.areaHeight),
      padding: const EdgeInsets.all(AppSpace.s16),
      decoration: BoxDecoration(
        color: cs.muted,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(LucideIcons.scanLine, size: 24, color: cs.mutedForeground),
          const SizedBox(height: AppSpace.s12),
          Text(
            keepAll(DietPhotoPicker.emptyTitle),
            semanticsLabel: DietPhotoPicker.emptyTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.heading.copyWith(color: cs.foreground),
          ),
          const SizedBox(height: AppSpace.s4),
          Text(
            'JPG/PNG 형식을 지원합니다.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(color: cs.mutedForeground),
          ),
        ],
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.bytes, required this.name, required this.cs});

  final Uint8List bytes;
  final String? name;
  final ShadColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: name ?? '선택한 음식 이미지',
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: cs.border),
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: ClipRRect(
          // 테두리 1 안쪽을 자른다.
          borderRadius: BorderRadius.circular(AppRadii.md - 1),
          child: Image.memory(
            bytes,
            height: DietPhotoPicker.previewHeight,
            width: double.infinity,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (BuildContext context, Object _, StackTrace? __) {
              return SizedBox(
                height: DietPhotoPicker.previewHeight,
                child: Center(
                  child: Icon(
                    LucideIcons.imageOff,
                    size: 24,
                    color: cs.mutedForeground,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// 운동 상세·입력 화면 뼈대 (docs/DESIGN_SYSTEM.md §5, §10, §13-2).
// AppScaffold와 같은 바탕·여백·당겨서 새로고침에, 하단 고정 바(AppBottomActionBar)와
// 끌어서 키보드 내리기를 더했다. 하단 바는 키보드가 올라오면 키보드 위로 올라간다.
// 공통 템플릿으로 올릴 후보다(AppScaffold에 bottomBar 지원).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/app_tokens.dart';

/// 상세 헤더 뒤로가기. 옛 NeoTopBar와 같게, 돌아갈 화면이 없으면 홈으로 간다.
void exerciseGoBack(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/dashboard');
  }
}

class ExerciseDetailScaffold extends StatelessWidget {
  const ExerciseDetailScaffold({
    super.key,
    required this.child,
    this.bottomBar,
    this.onRefresh,
  });

  /// 스크롤 영역 안의 내용(헤더 포함). 좌우 20 여백은 여기서 준다.
  final Widget child;

  /// 화면 아래 고정 바(AppBottomActionBar). null이면 바가 없다.
  final Widget? bottomBar;

  /// 지정하면 당겨서 새로고침을 켠다.
  final RefreshCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final ShadColorScheme cs = ShadTheme.of(context).colorScheme;
    final Widget? bar = bottomBar;
    return Scaffold(
      backgroundColor: cs.background,
      resizeToAvoidBottomInset: true,
      // Scaffold는 하단 바를 화면 맨 아래에 두므로 키보드 높이만큼 띄워 키보드 위에 보이게 한다.
      bottomNavigationBar: bar == null
          ? null
          : Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: bar,
            ),
      body: DefaultTextStyle(
        style: AppTextStyles.body.copyWith(color: cs.foreground),
        child: SafeArea(
          bottom: false,
          child: Builder(builder: (BuildContext body) => _scroll(body, cs)),
        ),
      ),
    );
  }

  Widget _scroll(BuildContext context, ShadColorScheme cs) {
    // 하단 바가 있으면 Scaffold가 아래 padding을 비우므로 16만 남는다(§5).
    final double bottomInset = MediaQuery.paddingOf(context).bottom;
    final Widget scroll = SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        AppSpace.s20,
        0,
        AppSpace.s20,
        bottomInset + AppSpace.s16,
      ),
      child: child,
    );
    if (onRefresh == null) return scroll;
    return RefreshIndicator(
      onRefresh: onRefresh!,
      color: cs.primary,
      backgroundColor: cs.card,
      child: scroll,
    );
  }
}

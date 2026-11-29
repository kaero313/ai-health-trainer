// 화면 모드(System·Light·Dark) 선택값 (docs/DESIGN_SYSTEM.md §18, §19-10).
// 기본값은 System이다. 고르면 shared_preferences에 저장하고, 앱 시작 때 main()이 먼저 읽어
// initialThemeModeProvider로 넘긴다. 그래서 첫 화면부터 저장된 모드로 그려진다.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String kThemeModeStorageKey = 'app_theme_mode';

/// 저장된 값을 ThemeMode로 바꾼다. 없거나 모르는 값이면 System.
ThemeMode parseThemeMode(String? stored) =>
    ThemeMode.values.asNameMap()[stored] ?? ThemeMode.system;

/// 앱 시작 때 읽은 저장값. main()이 override한다.
final initialThemeModeProvider = Provider<ThemeMode>((Ref ref) {
  return ThemeMode.system;
});

class AppThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.read(initialThemeModeProvider);

  /// 화면 모드를 바꾸고 저장한다.
  Future<void> select(ThemeMode mode) async {
    state = mode;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(kThemeModeStorageKey, mode.name);
  }
}

final appThemeModeProvider = NotifierProvider<AppThemeModeNotifier, ThemeMode>(
  AppThemeModeNotifier.new,
);

/// main()에서 runApp 전에 저장값을 읽는다.
Future<ThemeMode> loadSavedThemeMode() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  return parseThemeMode(prefs.getString(kThemeModeStorageKey));
}

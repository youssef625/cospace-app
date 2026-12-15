import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cospace_customer/core/storage/cache_helper.dart';
import 'package:cospace_customer/core/storage/local_keys.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(_loadInitialTheme());

  static ThemeMode _loadInitialTheme() {
    final stored = CacheHelper.getString(AppLocalKeys.themeMode);
    return stored == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  void toggleTheme() {
    final newMode =
        state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    CacheHelper.setString(
      AppLocalKeys.themeMode,
      newMode == ThemeMode.dark ? 'dark' : 'light',
    );
    emit(newMode);
  }

  bool get isDark => state == ThemeMode.dark;
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  final Box _settingsBox;
  static const _themeKey = 'theme_mode';

  ThemeCubit(this._settingsBox) : super(ThemeMode.system) {
    _loadTheme();
  }

  void _loadTheme() {
    final themeIndex = _settingsBox.get(_themeKey);
    if (themeIndex != null && themeIndex >= 0 && themeIndex < ThemeMode.values.length) {
      emit(ThemeMode.values[themeIndex]);
    } else {
      emit(ThemeMode.light); // Default to light mode if not set
    }
  }

  void toggleTheme() {
    final newMode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _settingsBox.put(_themeKey, newMode.index);
    emit(newMode);
  }
}

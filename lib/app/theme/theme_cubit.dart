import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/di/injection_container.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system) {
    _restore();
  }

  static const String _key = 'flux.theme_mode';

  Future<void> _restore() async {
    if (!sl.isRegistered<SharedPreferences>()) return;
    final raw = sl<SharedPreferences>().getString(_key);
    final mode = ThemeMode.values.firstWhere(
      (m) => m.name == raw,
      orElse: () => ThemeMode.system,
    );
    emit(mode);
  }

  Future<void> set(ThemeMode mode) async {
    emit(mode);
    if (sl.isRegistered<SharedPreferences>()) {
      await sl<SharedPreferences>().setString(_key, mode.name);
    }
  }

  Future<void> toggle() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await set(next);
  }
}

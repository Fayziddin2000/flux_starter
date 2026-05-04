import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/di/injection_container.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(const Locale('en')) {
    _restore();
  }

  static const String _key = 'flux.locale';
  static const List<Locale> supported = [Locale('en'), Locale('uz')];

  Future<void> _restore() async {
    if (!sl.isRegistered<SharedPreferences>()) return;
    final code = sl<SharedPreferences>().getString(_key);
    if (code != null && supported.any((l) => l.languageCode == code)) {
      emit(Locale(code));
    }
  }

  Future<void> set(Locale locale) async {
    emit(locale);
    if (sl.isRegistered<SharedPreferences>()) {
      await sl<SharedPreferences>().setString(_key, locale.languageCode);
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Session-only light, dark, or system theme.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system);

  void toggle(Brightness platformBrightness) {
    final resolved = switch (state) {
      ThemeMode.dark => ThemeMode.dark,
      ThemeMode.light => ThemeMode.light,
      ThemeMode.system => platformBrightness == Brightness.dark
          ? ThemeMode.dark
          : ThemeMode.light,
    };
    emit(resolved == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }
}

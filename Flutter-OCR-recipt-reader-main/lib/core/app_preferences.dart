import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

final localeProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    unawaited(_restore());
    return const Locale('en');
  }

  Future<void> _restore() async {
    final value = await ref
        .read(settingsRepositoryProvider)
        .getValue('locale', fallback: 'en');
    state = Locale(value);
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    await ref
        .read(settingsRepositoryProvider)
        .setValue('locale', locale.languageCode);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    unawaited(_restore());
    return ThemeMode.system;
  }

  Future<void> _restore() async {
    final value = await ref
        .read(settingsRepositoryProvider)
        .getValue('theme', fallback: 'system');
    state = ThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setTheme(ThemeMode mode) async {
    state = mode;
    await ref.read(settingsRepositoryProvider).setValue('theme', mode.name);
  }
}

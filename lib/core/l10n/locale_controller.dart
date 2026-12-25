import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/core/constants/storage_keys.dart';
import 'package:doctor_in_hou/core/storage/local_storage_service.dart';

/// Supported locales in the app.
abstract final class SupportedLocales {
  static const Locale en = Locale('en');
  static const Locale vi = Locale('vi');
  static const List<Locale> all = <Locale>[vi, en];
}

/// Persists and exposes the active [Locale]. `null` delegates to device locale.
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    final storage = ref.watch(localStorageServiceProvider);
    final code = storage.getString(StorageKeys.localeCode);
    if (code == null || code.isEmpty) {
      return SupportedLocales.vi;
    }
    return Locale(code);
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    await ref
        .read(localStorageServiceProvider)
        .setString(StorageKeys.localeCode, locale.languageCode);
  }
}

final localeControllerProvider =
    NotifierProvider<LocaleController, Locale?>(LocaleController.new);

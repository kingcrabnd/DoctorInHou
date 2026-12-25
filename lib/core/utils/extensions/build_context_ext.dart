import 'package:flutter/material.dart';

import 'package:doctor_in_hou/core/constants/app_constants.dart';
import 'package:doctor_in_hou/l10n/app_localizations.dart';

/// Ergonomic shorthand getters on [BuildContext].
extension BuildContextExt on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  MediaQueryData get mediaQuery => MediaQuery.of(this);

  AppLocalizations get l10n => AppLocalizations.of(this)!;

  void showSnackBar(
    String message, {
    bool isError = false,
  }) {
    final messenger = ScaffoldMessenger.of(this);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: AppConstants.snackBarDuration,
          backgroundColor: isError ? colorScheme.error : null,
        ),
      );
  }
}

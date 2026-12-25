import 'package:doctor_in_hou/core/constants/app_constants.dart';
import 'package:doctor_in_hou/core/utils/extensions/string_ext.dart';

/// Pure form field validators (easy to unit test without BuildContext).
abstract final class Validators {
  static String? requiredField(String? value, {String message = 'Required'}) {
    if (value == null || value.isBlank) {
      return message;
    }
    return null;
  }

  static String? email(
    String? value, {
    String emptyMessage = 'Email is required',
    String invalidMessage = 'Invalid email address',
  }) {
    if (value == null || value.isBlank) {
      return emptyMessage;
    }
    if (!value.isValidEmail) {
      return invalidMessage;
    }
    return null;
  }

  static String? password(
    String? value, {
    int minLength = AppConstants.minPasswordLength,
    String emptyMessage = 'Password is required',
    String? tooShortMessage,
  }) {
    if (value == null || value.isEmpty) {
      return emptyMessage;
    }
    if (value.length < minLength) {
      return tooShortMessage ?? 'Must be at least $minLength characters';
    }
    return null;
  }
}

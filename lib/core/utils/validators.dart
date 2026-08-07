import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Input validation helpers returning error strings (or null when valid).
abstract final class Validators {
  static String? required(
    String? value, {
    String message = 'This field is required',
  }) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  static String? amount(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter an amount';
    final v = double.tryParse(value.trim());
    if (v == null) return 'Enter a valid number';
    if (v <= 0) return 'Amount must be greater than zero';
    return null;
  }

  static String? optionalAmount(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final v = double.tryParse(value.trim());
    if (v == null) return 'Enter a valid number';
    if (v < 0) return 'Amount cannot be negative';
    return null;
  }

  static String? pin(String? value, {int length = 4}) {
    if (value == null || value.trim().isEmpty) return 'Enter a PIN';
    if (value.length != length) return 'PIN must be $length digits';
    if (int.tryParse(value) == null) return 'PIN must be digits only';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
    return valid ? null : 'Enter a valid email';
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter a name';
    return null;
  }
}

/// Text input formatters shared across screens.
abstract final class AppFormatters {
  /// Restricts a [TextEditingController] to digits, limiting to [maxLength].
  static TextInputFormatter digits({int? maxLength}) =>
      TextInputFormatter.withFunction((oldValue, newValue) {
        final filtered = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
        if (maxLength != null && filtered.length > maxLength) return oldValue;
        return newValue.copyWith(
          text: filtered,
          selection: TextSelection.collapsed(offset: filtered.length),
        );
      });

  /// Allows digits and a single decimal separator for amount fields.
  static TextInputFormatter amount({int maxDecimals = 2}) =>
      TextInputFormatter.withFunction((oldValue, newValue) {
        final pattern = RegExp(r'^\d{0,9}(\.\d{0,$maxDecimals})?');
        return pattern.hasMatch(newValue.text) ? newValue : oldValue;
      });
}

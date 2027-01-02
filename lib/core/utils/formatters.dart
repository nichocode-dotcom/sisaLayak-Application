import 'package:flutter/services.dart';

/// Formatting helpers for currency, time, and distance.
abstract final class Formatters {
  static String thousands(int amount) {
    final isNegative = amount < 0;
    final digits = amount.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return isNegative ? '-$buffer' : '$buffer';
  }

  static int? parseCurrency(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }

  static String rupiah(int amount) {
    final formatted = thousands(amount.abs());
    return amount < 0 ? '-Rp$formatted' : 'Rp$formatted';
  }

  static String time(DateTime value) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$hour.$minute';
  }

  static String timeWib(DateTime value) => '${time(value)} WIB';

  static String distanceKm(double km) {
    final formatted = km.toStringAsFixed(1).replaceAll('.', ',');
    return '$formatted km';
  }
}

/// Formats numeric text input with dot thousands separators (e.g. `10.000`).
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  const ThousandsSeparatorInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final rawDigits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (rawDigits.isEmpty) {
      return const TextEditingValue();
    }

    final parsed = int.tryParse(rawDigits);
    if (parsed == null) {
      return oldValue;
    }

    final formatted = Formatters.thousands(parsed);

    final selectionIndex = newValue.selection.end.clamp(0, newValue.text.length);
    final digitsBeforeCursor = newValue.text
        .substring(0, selectionIndex)
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length;

    var cursorOffset = 0;
    var seenDigits = 0;
    while (cursorOffset < formatted.length && seenDigits < digitsBeforeCursor) {
      if (RegExp(r'[0-9]').hasMatch(formatted[cursorOffset])) {
        seenDigits++;
      }
      cursorOffset++;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorOffset),
    );
  }
}

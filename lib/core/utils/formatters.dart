/// Formatting helpers for currency, time, and distance.
abstract final class Formatters {
  static String rupiah(int amount) {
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
    return isNegative ? '-Rp$buffer' : 'Rp$buffer';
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

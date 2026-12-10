/// Formats integer dollars the way the screens do: `14.476$`, `+1.450$`.
abstract final class MoneyFormat {
  /// "$2M" / "$5K" for round millions / thousands, as the game shows goals
  /// and limits ("Goal $5K", "Limit $2M"); else [amount].
  static String compact(int value) {
    if (value != 0 && value % 1000000 == 0) return '\$${value ~/ 1000000}M';
    if (value != 0 && value < 1000000 && value % 1000 == 0)
      return '\$${value ~/ 1000}K';
    return amount(value);
  }

  static String amount(int value, {bool signed = false}) {
    final negative = value < 0;
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    final sign = negative ? '-' : (signed ? '+' : '');
    return '$sign\$$buffer';
  }
}

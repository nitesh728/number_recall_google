import 'dart:math';

/// Generates completely offline, cryptographically uniform 10-digit numbers.
class NumberGenerator {
  NumberGenerator._();

  static final Random _random = Random.secure();

  /// Generates a random 10-digit string (each digit 0-9).
  /// Does not use real phone numbers or external data.
  static String generateTenDigitNumber() {
    final buffer = StringBuffer();
    for (int i = 0; i < 10; i++) {
      buffer.write(_random.nextInt(10));
    }
    return buffer.toString();
  }

  /// Formats a 10-digit string into readable groups (e.g. "482 910 3754")
  /// for easier visual scanning during memorization.
  static String formatForDisplay(String digits) {
    if (digits.length != 10) return digits;
    return '${digits.substring(0, 3)}  ${digits.substring(3, 6)}  ${digits.substring(6, 10)}';
  }
}

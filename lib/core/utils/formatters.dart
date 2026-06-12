import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final NumberFormat _currencyFormat = NumberFormat.decimalPattern('en_IN');
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('dd/MMM/yyyy hh:mm a');

  /// Formats a number as Indian Rupees, e.g. 125000 -> "₹1,25,000".
  static String currency(num amount) {
    final isNegative = amount < 0;
    final formatted = _currencyFormat.format(amount.abs());
    return '${isNegative ? '-' : ''}₹$formatted';
  }

  /// DD/MM/YYYY
  static String date(DateTime date) => _dateFormat.format(date);

  /// DD/MMM/YYYY hh:mm AM/PM
  static String dateTime(DateTime dateTime) => _dateTimeFormat.format(dateTime);

  /// Masks an Aadhaar number as "XXXX XXXX 1234".
  static String maskAadhaar(String aadhaar) {
    final digits = aadhaar.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 12) return aadhaar;
    return 'XXXX XXXX ${digits.substring(8)}';
  }

  /// Masks a 10-digit phone number as "XXXXXX5432".
  static String maskPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return phone;
    final lastFour = digits.substring(digits.length - 4);
    return '${'X' * (digits.length - 4)}$lastFour';
  }

  /// Masks an email as "j***n@example.com".
  static String maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final name = parts[0];
    final domain = parts[1];
    if (name.length <= 2) {
      return '${name[0]}***@$domain';
    }
    return '${name[0]}${'*' * (name.length - 2)}${name[name.length - 1]}@$domain';
  }

  /// Masks a PAN number, revealing only first 5 and last 1 chars: "ABCDE****F".
  static String maskPan(String pan) {
    if (pan.length != 10) return pan;
    return '${pan.substring(0, 5)}****${pan.substring(9)}';
  }

  /// Masks a bank account number, revealing only the last 4 digits.
  static String maskBankAccount(String accountNumber) {
    final digits = accountNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length <= 4) return accountNumber;
    final lastFour = digits.substring(digits.length - 4);
    return '${'X' * (digits.length - 4)}$lastFour';
  }
}

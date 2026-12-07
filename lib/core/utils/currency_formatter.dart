import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _numberFormat = NumberFormat('#,##0', 'en_US');

  static String format(num amount, {String currency = 'Rs.'}) {
    final rounded = amount.round();
    return '$currency ${_numberFormat.format(rounded)}';
  }

  static String formatRange(num halfPrice, num fullPrice, {String currency = 'Rs.'}) {
    if (halfPrice <= 0 && fullPrice <= 0) {
      return 'Price TBD';
    }
    if (halfPrice <= 0) {
      return format(fullPrice, currency: currency);
    }
    if (fullPrice <= 0 || halfPrice == fullPrice) {
      return format(halfPrice, currency: currency);
    }
    return '$currency ${_numberFormat.format(halfPrice.round())} - ${_numberFormat.format(fullPrice.round())}';
  }

  static String formatDateTime(DateTime dt) {
    return DateFormat('MMM d, yyyy · hh:mm a').format(dt.toLocal());
  }

  static String formatShortTime(DateTime dt) {
    final now = DateTime.now();
    final local = dt.toLocal();
    if (local.year == now.year &&
        local.month == now.month &&
        local.day == now.day) {
      return 'Today, ${DateFormat('hh:mm a').format(local)}';
    }
    return DateFormat('MMM d, hh:mm a').format(local);
  }

  /// Normalizes a Pakistani phone number for WhatsApp Click-to-Chat (`92` + local digits without leading 0).
  static String normalizePakistanPhoneForWhatsApp(String rawPhone) {
    final digits = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    if (digits.startsWith('0092')) {
      return digits.substring(2);
    }
    if (digits.startsWith('92')) {
      return digits;
    }
    if (digits.startsWith('0')) {
      return '92${digits.substring(1)}';
    }
    return '92$digits';
  }
}

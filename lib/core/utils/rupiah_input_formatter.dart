import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Memformat input angka menjadi rupiah secara langsung saat mengetik.
/// Contoh: mengetik `1500000` tampil sebagai `Rp 1.500.000`.
class RupiahInputFormatter extends TextInputFormatter {
  static final NumberFormat _format = NumberFormat.decimalPattern('id_ID');

  /// Memformat angka menjadi teks isian awal, mis. `750000` -> `Rp 750.000`.
  static String format(num value) => 'Rp ${_format.format(value)}';

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();

    final text = 'Rp ${_format.format(int.parse(digits))}';
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

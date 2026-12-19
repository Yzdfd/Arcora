import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:arcora/core/constants/app_constants.dart';

/// Kumpulan fungsi format tampilan & konversi data (rupiah, tanggal, nomor HP).
abstract final class Formatters {
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  static final NumberFormat _compact = NumberFormat.compact(locale: 'id_ID');
  static final DateFormat _date = DateFormat('d MMM yyyy', 'id_ID');
  static final DateFormat _dbDate = DateFormat('yyyy-MM-dd');

  /// Contoh: `750000` -> `Rp 750.000`.
  static String rupiah(num value) => _currency.format(value);

  /// Format ringkas untuk sumbu grafik. Contoh: `7500000` -> `7,5 jt`.
  static String compact(num value) => _compact.format(value);

  /// Contoh: `2025-10-12` -> `12 Okt 2025`.
  static String date(DateTime value) => _date.format(value);

  /// Contoh: `12 Okt 2025 - 12 Nov 2025`.
  static String dateRange(DateTimeRange range) =>
      '${date(range.start)} - ${date(range.end)}';

  /// Format tanggal untuk dikirim ke kolom `date` Postgres (`yyyy-MM-dd`).
  static String toDbDate(DateTime value) => _dbDate.format(value);

  /// Membaca tanggal dari kolom `date` Postgres.
  static DateTime fromDbDate(String value) => DateTime.parse(value);

  /// Mengambil angka saja dari teks input. Contoh: `Rp 1.500.000` -> `1500000`.
  static int digitsToInt(String text) =>
      int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  /// Menyeragamkan nomor HP ke format DB `62xxxxxxxxxx`.
  ///
  /// Contoh: `0812-3456-7890` -> `6281234567890`, `+62 812...` -> `62812...`.
  static String normalizePhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0')) {
      digits = '${AppConstants.countryCode}${digits.substring(1)}';
    } else if (digits.startsWith('8')) {
      digits = '${AppConstants.countryCode}$digits';
    }
    return digits;
  }

  /// Menampilkan nomor tersimpan secara rapi. Contoh: `+62 81234567890`.
  static String displayPhone(String stored) {
    if (stored.length <= 2) return stored;
    return '+${stored.substring(0, 2)} ${stored.substring(2)}';
  }
}

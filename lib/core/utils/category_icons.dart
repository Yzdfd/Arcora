import 'package:flutter/material.dart';

/// Memetakan nama kategori ke ikon. Karena kategori dinamis (dikelola pengguna),
/// ikon dicari lewat kata kunci pada nama; bila tak cocok dipakai ikon default.
abstract final class CategoryIcons {
  /// Mengembalikan ikon yang paling sesuai untuk [categoryName].
  static IconData forName(String categoryName) {
    final name = categoryName.toLowerCase();
    bool has(List<String> keys) => keys.any(name.contains);

    if (has(['bahan', 'material'])) return Icons.inventory_2_outlined;
    if (has(['listrik', 'utilit', 'air'])) return Icons.bolt_outlined;
    if (has(['alat', 'peralatan', 'equipment'])) return Icons.build_outlined;
    if (has(['transport', 'bensin', 'kirim'])) return Icons.local_shipping_outlined;
    if (has(['operasional'])) return Icons.settings_outlined;
    if (has(['dp', 'pelunasan', 'pesanan'])) return Icons.payments_outlined;
    if (has(['jasa', 'service', 'las'])) return Icons.handyman_outlined;
    if (has(['proyek', 'project'])) return Icons.assignment_outlined;
    return Icons.category_outlined;
  }
}

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/core/models/enums.dart';
import 'package:arcora/features/categories/data/transaction_category.dart';

/// Akses data tabel `kategori_transaksi`.
class CategoryRepository {
  CategoryRepository(this._client);

  final SupabaseClient _client;

  /// Mengambil semua kategori, diurutkan menurut nama.
  Future<List<TransactionCategory>> fetchAll() async {
    final rows = await _client.from(DbTables.categories).select().order('nama_kategori');
    return rows.map(TransactionCategory.fromMap).toList();
  }

  /// Menambah kategori baru untuk [type] tertentu.
  Future<TransactionCategory> create({
    required String name,
    required TransactionType type,
  }) async {
    final row = await _client
        .from(DbTables.categories)
        .insert({'nama_kategori': name.trim(), 'jenis': type.dbValue})
        .select()
        .single();
    return TransactionCategory.fromMap(row);
  }

  /// Mengubah nama kategori. Jenis sengaja tidak bisa diubah agar transaksi
  /// lama tidak menjadi tidak konsisten dengan jenisnya (aturan bisnis PRD).
  Future<void> rename({required String id, required String name}) async {
    await _client
        .from(DbTables.categories)
        .update({'nama_kategori': name.trim()})
        .eq('id_kategori', id);
  }

  /// Menghapus kategori. Database menolak (RESTRICT) bila sudah dipakai transaksi.
  Future<void> delete(String id) async {
    await _client.from(DbTables.categories).delete().eq('id_kategori', id);
  }

  /// Mencari kategori bernama [name] pada [type]; membuatnya jika belum ada.
  /// Dipakai untuk kategori otomatis "DP Pesanan".
  Future<String> findOrCreateId({
    required String name,
    required TransactionType type,
  }) async {
    final existing = await _client
        .from(DbTables.categories)
        .select('id_kategori')
        .eq('jenis', type.dbValue)
        .ilike('nama_kategori', name)
        .limit(1)
        .maybeSingle();
    if (existing != null) return existing['id_kategori'] as String;
    return (await create(name: name, type: type)).id;
  }
}

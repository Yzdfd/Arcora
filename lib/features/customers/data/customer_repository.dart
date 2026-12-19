import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/features/customers/data/customer.dart';

/// Akses data tabel `pelanggan`.
class CustomerRepository {
  CustomerRepository(this._client);

  final SupabaseClient _client;

  /// Mengambil semua pelanggan urut nama.
  Future<List<Customer>> fetchAll() async {
    final rows = await _client.from(DbTables.customers).select().order('nama');
    return rows.map(Customer.fromMap).toList();
  }

  /// Menambah pelanggan baru.
  Future<Customer> create(CustomerDraft draft) async {
    final row = await _client.from(DbTables.customers).insert(draft.toMap()).select().single();
    return Customer.fromMap(row);
  }

  /// Mengubah data pelanggan.
  Future<Customer> update(String id, CustomerDraft draft) async {
    final row = await _client
        .from(DbTables.customers)
        .update(draft.toMap())
        .eq('id_pelanggan', id)
        .select()
        .single();
    return Customer.fromMap(row);
  }

  /// Hard delete. Sesuai DB (CASCADE) seluruh pesanan pelanggan ikut terhapus,
  /// sedangkan transaksi kas tetap tersimpan (id_pesanan menjadi NULL).
  Future<void> delete(String id) async {
    await _client.from(DbTables.customers).delete().eq('id_pelanggan', id);
  }
}

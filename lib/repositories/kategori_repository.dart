import 'package:supabase_flutter/supabase_flutter.dart';

class KategoriRepository {
  final supabase = Supabase.instance.client;

  Future<void> tampilkanSemuaKategori() async {
  try {
    final data = await supabase
        .from('pengguna')
        .select();

    print('DATA PENGGUNA: $data');
    print('JUMLAH BARIS: ${data.length}');
  } catch (e, stackTrace) {
    print('GAGAL MENGAMBIL DATA: $e');
    print(stackTrace);
  }
}

}
# Catatan Perubahan, Penambahan & Asumsi

Dokumen ini menjawab: *"kalau ada perubahan, di mana berubahnya / ketambahannya"*.
Sumber: PRD (teks), dokumentasi database (di akhir PRD), dan 14 gambar desain UI di PRD.

## A. Konflik antar bagian PRD - dan yang dipilih

| Topik | Konflik | Yang dipakai | Lokasi |
|---|---|---|---|
| Nama aplikasi | PRD "WeldFinance", desain "Arcora" | **WeldFinance** (1 konstanta, mudah diganti) | `core/constants/app_constants.dart` |
| Hapus data | Teks PRD: soft delete; Lampiran A & DB: **hard delete** | Hard delete + dialog peringatan | semua `*_screen.dart` yang menghapus |
| Tabel `pengguna` punya `password_hash` | PRD: password tidak disimpan di tabel aplikasi | Kolom tidak dipakai; auth penuh via Supabase Auth. SQL membuatnya nullable | `supabase/schema_additions.sql` §1 |
| `transaksi_kas.id_pesanan` | Ada di tabel relasi, tidak ada di daftar kolom | Dianggap ada (nullable, SET NULL) | `transaction_repository.dart` |
| DP | DB: `pesanan.jumlah_dp`; PRD: DP = transaksi pembayaran | Keduanya: DP disimpan di pesanan **dan** otomatis dicatat sebagai transaksi pemasukan "DP Pesanan" agar kas & sisa tagihan konsisten | `order_repository.dart` `create()` |
| Role | RLS menyebut `developer`; PRD hanya owner/admin | Hanya owner & admin | `app_user.dart` |
| Pilihan "login sebagai owner/admin" | PRD: tidak boleh jadi dasar otorisasi; desain tidak punya | **Tidak dibuat**; role dibaca dari DB setelah login | `login_screen.dart`, `auth_repository.dart` |

## B. Perubahan dari desain UI

| Desain | Menjadi | Alasan | Lokasi |
|---|---|---|---|
| Bahasa Inggris | Bahasa Indonesia | Pengguna & PRD berbahasa Indonesia | seluruh UI |
| Kategori tetap (Service/Project/Material...) | Kategori dinamis dari database | PRD: kategori dikelola owner & admin | `transaction_form_screen.dart` |
| Menu cepat "Settings" | "Pelanggan" | Pengaturan sudah ada di tab Profil; pelanggan wajib diakses cepat | `home_screen.dart` |
| Invoice: tabel item (Qty/Harga), diskon, jatuh tempo | Satu baris pekerjaan | DB hanya punya `nilai_pesanan` | `order_detail_screen.dart` |
| Status Paid / Pending / **Overdue** | Lunas / Belum Lunas | Tidak ada kolom jatuh tempo, "Overdue" belum bisa dihitung | `orders_screen.dart` |
| Tombol **Download Invoice** | **Kirim via WhatsApp** | PRD: PDF belum disetujui; WhatsApp adalah kebutuhan (Opsi A) | `order_detail_screen.dart` |
| Total Balance (Laporan) | **Estimasi Laba** (selisih kas) + catatan rumus | PRD: laba "bikin sendiri", tapi tidak boleh disamakan dengan laba akuntansi | `reports_screen.dart` |
| Lokasi "Jakarta" di profil | Email | Tidak ada kolom lokasi | `profile_screen.dart` |
| Kolom Phone Number di registrasi | Opsional, disimpan di metadata Auth | Tabel `pengguna` tak punya kolom HP | `register_screen.dart` |
| Status transaksi "Completed" | "Tercatat" | Tidak ada status di DB | `transaction_detail_screen.dart` |
| Nama/lokasi bengkel di profil | Konstanta | Belum ada tabel pengaturan bengkel | `app_constants.dart` |

## C. Penambahan (tidak ada di desain)

- **Pelanggan** (CRUD, nomor WA dinormalisasi ke `62...` sesuai constraint DB) - `features/customers/`
- **Kategori transaksi** (tambah/ubah nama/hapus; hapus ditolak DB bila sudah dipakai) - `features/categories/`
- **Kelola pengguna** (owner membuat admin) + Edge Function - `features/users/`, `supabase/functions/`
- **Pembayaran bertahap**: pilih "Pesanan terkait" saat mencatat pemasukan; tombol *Catat Pembayaran*; riwayat pembayaran; sisa tagihan = nilai pesanan - pembayaran valid - `orders/`, `transactions/`
- **Sinkron status pembayaran/DP** setiap transaksi ditambah/diubah/dihapus - `payment_sync.dart`
  (trigger DB bawaan hanya menangani kasus DP = nilai pesanan)
- **Filter** periode, jenis, kategori, pelanggan (Transaksi & Laporan) - `transaction_filter_sheet.dart`
- **Status pengerjaan** pesanan (menunggu/dikerjakan/selesai/diambil) bisa diubah dari detail
- **Ganti password**, empty state bermaskot, pull-to-refresh, pesan error ramah
- Rincian donut bisa beralih Pengeluaran/Pemasukan; grafik batang otomatis harian/mingguan/bulanan

## D. Keputusan terbuka PRD -> asumsi sementara (mudah diubah)

| Keputusan | Asumsi saat ini | Cara mengubah |
|---|---|---|
| Pembayaran berlebih | **Ditolak** dengan pesan sisa tagihan | `AppConstants.allowOverpayment` |
| WhatsApp | Opsi A: buka WhatsApp dengan pesan siap; **tidak ada status "terkirim"** | `whatsapp_service.dart` |
| Laba | Estimasi = pemasukan - pengeluaran, diberi label jelas | `report_calculator.dart` |
| Saldo kas | Total semua transaksi, **tanpa saldo awal** | `home_screen.dart` |
| Periode default | Bulan berjalan | `TransactionFilter.thisMonth()` |
| Status pesanan | 4 status dari DB, semua perpindahan diizinkan | `order_repository.dart` |
| Kredensial admin | Owner mengisi email + password awal | `admin_form_screen.dart` |
| Hak akses admin | Pelanggan, pesanan, transaksi, kategori (sesuai RLS di dokumentasi DB); tanpa kelola pengguna | RLS + `users_screen.dart` |
| Edit/nonaktifkan/reset/hapus akun | **Belum dibuat** (PRD: perlu konfirmasi) | - |

## E. Sengaja tidak dibuat (di luar cakupan PRD)

Laporan PDF/Excel, inventaris, penggajian, multi-bengkel, WhatsApp API otomatis, notifikasi,
mode gelap, offline. Menu *Notifikasi* & *Tampilan* tetap tampil seperti desain tetapi berisi
"belum tersedia".

## F. Keamanan - mohon dibaca

1. PRD memuat URL dan **publishable key** Supabase. Kunci itu memang publik dan boleh ada di aplikasi,
   **asal RLS benar**. `service_role`/secret key tidak ada di kode ini dan tidak boleh ditaruh di Flutter.
2. RLS pada dokumentasi DB memakai `auth.role()` ("semua pengguna login"). Dengan sign-up publik terbuka,
   orang asing yang mendaftar dapat membaca semua data. `schema_additions.sql` §3 membatasi akses ke akun
   yang ada di tabel `pengguna`. **Sangat disarankan dijalankan**, dan matikan sign-up publik setelah owner terdaftar.
3. Otorisasi sebenarnya di database (RLS) dan Edge Function (cek owner di server), bukan hanya di tampilan Flutter.

## G. Yang perlu Anda verifikasi saat pertama kali menjalankan

- Query memakai relasi (`kategori_transaksi(...)`, `pengguna(...)`, `pesanan(pelanggan(...))`). Pastikan foreign key
  di Supabase benar-benar ada, jika tidak muncul error "Could not find a relationship".
- Nilai enum `peran` harus punya label `owner` dan `admin`.
- Versi paket di `pubspec.yaml` ditulis dari pengetahuan saya tanpa bisa `pub get`; sesuaikan bila ada konflik.

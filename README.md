# Arcora (Flutter + Supabase)

Aplikasi mobile manajemen keuangan & operasional bengkel las (satu bengkel, role **owner** & **admin**),
dibuat dari PRD `WeldFinance_PRD.docx`. Sejak v1 produk bernama **Arcora**.

> **Daftar lengkap yang diubah / ditambah / diasumsikan: lihat [`docs/CATATAN_PERUBAHAN.md`](docs/CATATAN_PERUBAHAN.md).**
> Di dalam kode, tag `[DIUBAH]`, `[DITAMBAH]`, dan `[CATATAN]` pada komentar menandai lokasinya.

## Cara menjalankan

> Kode ini ditulis tanpa Flutter SDK di lingkungan pembuatnya, jadi **belum pernah dikompilasi/dijalankan**.
> Jalankan `flutter analyze` lebih dulu; bila ada error kecil karena beda versi paket, perbaikannya biasanya satu baris.

1. **Buat platform Android/iOS** (folder `android/` & `ios/` belum disertakan):
   ```bash
   flutter create . --project-name arcora --org com.arcora
   flutter pub get
   ```
2. **Android - izin internet.** Tambahkan di `android/app/src/main/AndroidManifest.xml`
   (di atas `<application>`), karena build release membutuhkannya:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
3. **Database.** Buka Supabase > SQL Editor, jalankan `supabase/schema_additions.sql`
   (trigger owner, RLS ketat, kategori awal). Baca komentarnya dulu.
4. **Edge Function `manage-user`** (dibutuhkan menu *Kelola Pengguna* dan *Akun Saya*; menggantikan
   `create-admin` versi sebelumnya, yang boleh dihapus):
   ```bash
   supabase functions deploy manage-user
   ```
   Lewat dashboard: Edge Functions > Deploy new function > nama **`manage-user`** > tempel isi
   `supabase/functions/manage-user/index.ts`. Bila muncul 401 "Invalid JWT", matikan opsi *Verify JWT* pada function ini.
5. **Pengaturan Auth di Supabase.** Rekomendasi: matikan *Confirm email* (atau siap dengan alur konfirmasi),
   dan setelah owner terdaftar, matikan *Allow new users to sign up* (admin tetap bisa dibuat lewat function).
6. **Jalankan:**
   ```bash
   flutter run
   # opsional, ganti kredensial tanpa mengubah kode:
   # flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_PUBLISHABLE_KEY=...
   ```
7. **Ikon & splash bawaan sistem:**
   ```bash
   dart run flutter_launcher_icons
   dart run flutter_native_splash:create
   ```
   Lalu ganti nama yang tampil di HP: `android:label="Arcora"` (AndroidManifest.xml) dan
   `CFBundleDisplayName` = `Arcora` (ios/Runner/Info.plist).
8. **Tes:** `flutter test`

Font Poppins diunduh `google_fonts` saat pertama kali dipakai (butuh internet). Untuk offline penuh,
unduh file font ke `assets/fonts/` dan daftarkan di `pubspec.yaml`.

## Struktur folder

```
lib/
├── main.dart                    # titik masuk: init tanggal ID + Supabase
├── app/                         # perakitan aplikasi
│   ├── app.dart                 #   MaterialApp.router, tema, lokalisasi
│   ├── router.dart              #   daftar rute, transisi halaman, guard login (AppRoutes)
│   ├── main_shell.dart          #   bottom navigation 4 tab + transisi antar tab
│   └── data_refresh.dart        #   memuat ulang cache data setelah perubahan
├── core/                        # dipakai lintas fitur
│   ├── config/                  #   env.dart (URL & publishable key Supabase)
│   ├── constants/               #   nama aplikasi, role, aturan bisnis, nama tabel
│   ├── errors/                  #   AppException + terjemah error ke pesan ramah
│   ├── models/                  #   enum DB (jenis transaksi, status pekerjaan, dll.)
│   ├── providers/               #   SupabaseClient, stream login, mode tema (terang/gelap)
│   ├── theme/                   #   palet terang/gelap (AppPalette) & ThemeData (Poppins)
│   ├── utils/                   #   formatter rupiah/tanggal/HP, validator, ikon kategori
│   └── widgets/                 #   tombol, input, kartu, skeleton shimmer, chip, dialog, dll.
└── features/                    # satu folder per fitur: data -> providers -> presentation
    ├── auth/                    #   splash animasi, login, repository Auth
    ├── home/                    #   beranda
    ├── transactions/            #   daftar, filter, form, detail, sukses (buku kas)
    ├── orders/                  #   pesanan/invoice, pembayaran bertahap, WhatsApp
    ├── customers/               #   CRUD pelanggan
    ├── categories/              #   CRUD kategori transaksi
    ├── reports/                 #   analisis: kalkulator (domain) + grafik
    ├── profile/                 #   profil, Akun Saya (ubah nama/email/password), tampilan tema
    └── users/                   #   owner: CRUD akun admin
supabase/
├── schema_additions.sql         # trigger owner, RLS ketat, kategori awal
└── functions/manage-user/       # Edge Function kelola akun (service_role hanya di server)
docs/CATATAN_PERUBAHAN.md        # semua perubahan, penambahan, asumsi, keputusan terbuka
test/                            # unit test formatter & kalkulator laporan
```

**Pola kode:** `presentation` (UI) -> `providers` (Riverpod) -> `data` (repository + model).
UI tidak pernah memanggil Supabase langsung; semua query ada di repository.

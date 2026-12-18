# TokoKu Demo

Aplikasi demo untuk pembinaan LKS IT Software Solution for Business, SMK Negeri 1 Garut.
Satu kode Flutter untuk mobile (Android, iOS) dan desktop (Windows, macOS, Linux).
Studi kasusnya toko alat tulis dan buku, sengaja bukan LKS Mart, dan data memakai memori
dan berkas JSON lokal supaya jalan tanpa database atau internet.

## Menjalankan

Folder ini baru berisi `lib/`, `assets/`, `test/`, dan `pubspec.yaml`. Folder platform
dibuat Flutter sekali saja:

```
flutter create . --platforms=android,ios,windows,macos,linux
flutter pub get
flutter run -d windows     # atau macos, linux, atau id perangkat Android
```

Memilih satu platform saja juga boleh, misalnya `--platforms=windows,android`.
Tes: `flutter test`.

## Akun demo

| Username | Password | Setelah login |
| --- | --- | --- |
| admin | admin123 | Log Activity |
| gudang | gudang123 | Kelola Buku |
| kasir | kasir123 | Transaksi (kosong, untuk dikerjakan peserta) |

Semua role juga punya tab Katalog.

## Alur demo

1. **Login dan role** (`lib/pages/login_page.dart`, `lib/data/store.dart`): coba kosong, coba
   password salah, lalu masuk. Menu berubah sesuai role (`lib/pages/shell.dart`).
2. **Log** (admin): setiap login dan logout tercatat, seperti tbl_log di soal.
3. **Pola CRUD** (gudang, `lib/pages/books_page.dart`): cari dari huruf awal (`startsWith`,
   setara `LIKE 'kata%'`), tambah dan edit dengan validasi angka, hapus dengan konfirmasi.
4. **Pola Android** (semua role, `lib/pages/catalog_page.dart`): ambil JSON, ubah jadi objek,
   tampilkan, tangani error. Nyalakan "Simulasi koneksi gagal" untuk menunjukkan pesan error
   dan tombol coba lagi. Quantity mengubah total, dan Bayar Sekarang tanpa item memunculkan
   "Pilih terlebih dahulu item".
5. **Responsif**: lebarkan jendela desktop sampai menu pindah dari bawah ke samping.

## Titik latihan untuk peserta

- Halaman Transaksi kasir (keranjang, total, kembalian, nomor HP pelanggan).
- Simpan invoice sebagai PDF.
- Filter Log Activity per tanggal.
- Mengganti `CatalogRepository.fetch()` dengan HTTP request ke API sungguhan.
- Mengganti data memori di `AppStore` dengan database.

## Batasan

- Password disimpan polos di memori hanya untuk demo. Di produk nyata dienkripsi atau di-hash.
- Data hilang saat aplikasi ditutup.

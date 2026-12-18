import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'models.dart';

/// Pengganti database untuk demo: semua data disimpan di memori.
/// Pada soal lomba, bagian ini diganti SQL Server (desktop) atau API (Android).
class AppStore extends ChangeNotifier {
  final List<User> users = const [
    User('admin', 'admin123', Role.admin),
    User('gudang', 'gudang123', Role.gudang),
    User('kasir', 'kasir123', Role.kasir),
  ];

  final List<LogEntry> logs = [];

  final List<Book> books = [
    Book(id: 1, judul: 'Algoritma Dasar', penulis: 'Sari Wulandari', stok: 12, harga: 65000),
    Book(id: 2, judul: 'Basis Data untuk Pemula', penulis: 'Budi Hartono', stok: 8, harga: 72000),
    Book(id: 3, judul: 'Belajar Kotlin', penulis: 'Dewi Lestari', stok: 15, harga: 80000),
    Book(id: 4, judul: 'Jaringan Komputer', penulis: 'Rahmat Hidayat', stok: 5, harga: 58000),
    Book(id: 5, judul: 'Pemrograman Flutter', penulis: 'Andi Prakoso', stok: 20, harga: 90000),
    Book(id: 6, judul: 'Desain Antarmuka', penulis: 'Maya Putri', stok: 7, harga: 68000),
  ];
  int _nextId = 7;

  User? current;

  /// Mengembalikan pesan error, atau null jika berhasil.
  String? login(String username, String password) {
    if (username.isEmpty || password.isEmpty) {
      return 'Username dan password wajib diisi';
    }
    final match = users.where(
      (u) => u.username == username && u.password == password,
    );
    if (match.isEmpty) return 'Username atau password salah';
    current = match.first;
    _log('Login');
    notifyListeners();
    return null;
  }

  void logout() {
    _log('Logout');
    current = null;
    notifyListeners();
  }

  void _log(String aksi) {
    logs.add(LogEntry(DateTime.now(), current?.username ?? '-', aksi));
  }

  /// Pencarian dari huruf awal judul (setara LIKE 'kata%').
  List<Book> searchBooks(String prefix) {
    final p = prefix.trim().toLowerCase();
    if (p.isEmpty) return List.of(books);
    return books.where((b) => b.judul.toLowerCase().startsWith(p)).toList();
  }

  void addBook(String judul, String penulis, int stok, int harga) {
    books.add(Book(
      id: _nextId++,
      judul: judul,
      penulis: penulis,
      stok: stok,
      harga: harga,
    ));
    notifyListeners();
  }

  void updateBook(Book b, String judul, String penulis, int stok, int harga) {
    b.judul = judul;
    b.penulis = penulis;
    b.stok = stok;
    b.harga = harga;
    notifyListeners();
  }

  void deleteBook(Book b) {
    books.remove(b);
    notifyListeners();
  }
}

final store = AppStore();

/// Pola Android: request, ubah JSON jadi objek, tampilkan, tangani error.
/// Di sini "API"-nya berkas JSON lokal supaya demo jalan tanpa internet.
/// Untuk API sungguhan, ganti isi fetch() dengan HTTP request.
class CatalogRepository {
  static Future<List<CatalogItem>> fetch({bool fail = false}) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (fail) throw Exception('Koneksi gagal');
    final raw = await rootBundle.loadString('assets/katalog.json');
    final data = jsonDecode(raw) as List<dynamic>;
    return data
        .map((e) => CatalogItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

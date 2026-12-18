enum Role { admin, gudang, kasir }

class User {
  final String username;
  final String password;
  final Role role;
  const User(this.username, this.password, this.role);
}

class Book {
  final int id;
  String judul;
  String penulis;
  int stok;
  int harga;
  Book({
    required this.id,
    required this.judul,
    required this.penulis,
    required this.stok,
    required this.harga,
  });
}

class LogEntry {
  final DateTime waktu;
  final String username;
  final String aksi;
  LogEntry(this.waktu, this.username, this.aksi);
}

class CatalogItem {
  final int id;
  final String nama;
  final int harga;
  final String kategori;
  const CatalogItem({
    required this.id,
    required this.nama,
    required this.harga,
    required this.kategori,
  });

  factory CatalogItem.fromJson(Map<String, dynamic> json) => CatalogItem(
        id: json['id'] as int,
        nama: json['nama'] as String,
        harga: json['harga'] as int,
        kategori: json['kategori'] as String,
      );
}

/// 12500 -> "Rp12.500"
String rp(int v) {
  final s = v.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return 'Rp$b';
}

String two(int n) => n.toString().padLeft(2, '0');

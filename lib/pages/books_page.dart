import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/store.dart';

/// Pola CRUD: daftar, cari dari huruf awal, tambah, edit, hapus dengan konfirmasi.
class BooksPage extends StatefulWidget {
  const BooksPage({super.key});

  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> {
  String _query = '';

  Future<void> _form({Book? book}) async {
    final formKey = GlobalKey<FormState>();
    final judul = TextEditingController(text: book?.judul ?? '');
    final penulis = TextEditingController(text: book?.penulis ?? '');
    final stok = TextEditingController(text: book?.stok.toString() ?? '');
    final harga = TextEditingController(text: book?.harga.toString() ?? '');

    String? wajib(String? v, String nama) =>
        (v == null || v.trim().isEmpty) ? '$nama wajib diisi' : null;
    String? angka(String? v, String nama) {
      final n = int.tryParse((v ?? '').trim());
      return (n == null || n < 0) ? '$nama harus berupa angka' : null;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(book == null ? 'Tambah buku' : 'Edit buku'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(
                  controller: judul,
                  decoration: const InputDecoration(labelText: 'Judul'),
                  validator: (v) => wajib(v, 'Judul'),
                ),
                TextFormField(
                  controller: penulis,
                  decoration: const InputDecoration(labelText: 'Penulis'),
                  validator: (v) => wajib(v, 'Penulis'),
                ),
                TextFormField(
                  controller: stok,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Stok'),
                  validator: (v) => angka(v, 'Stok'),
                ),
                TextFormField(
                  controller: harga,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Harga satuan'),
                  validator: (v) => angka(v, 'Harga'),
                ),
              ]),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (ok == true) {
      final s = int.parse(stok.text.trim());
      final h = int.parse(harga.text.trim());
      if (book == null) {
        store.addBook(judul.text.trim(), penulis.text.trim(), s, h);
      } else {
        store.updateBook(book, judul.text.trim(), penulis.text.trim(), s, h);
      }
    }
    judul.dispose();
    penulis.dispose();
    stok.dispose();
    harga.dispose();
  }

  Future<void> _delete(Book b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus buku?'),
        content: Text('"${b.judul}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) store.deleteBook(b);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: 'Cari dari huruf awal judul',
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: ListenableBuilder(
            listenable: store,
            builder: (context, _) {
              final list = store.searchBooks(_query);
              if (list.isEmpty) {
                return const Center(child: Text('Data tidak ditemukan'));
              }
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final b = list[i];
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: ListTile(
                      title: Text(b.judul),
                      subtitle: Text(
                          '${b.penulis} · stok ${b.stok} · ${rp(b.harga)}'),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(
                          tooltip: 'Edit',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _form(book: b),
                        ),
                        IconButton(
                          tooltip: 'Hapus',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _delete(b),
                        ),
                      ]),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ]),
    );
  }
}

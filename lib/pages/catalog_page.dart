import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/store.dart';

/// Pola Android: ambil daftar dari JSON, tampilkan, cari nama,
/// ubah quantity, total otomatis, bayar dan invoice.
class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  bool _fail = false;
  late Future<List<CatalogItem>> _future = CatalogRepository.fetch(fail: _fail);
  List<CatalogItem> _all = [];
  final Map<int, int> _qty = {};
  String _query = '';

  void _reload() {
    setState(() {
      _future = CatalogRepository.fetch(fail: _fail);
    });
  }

  void _change(CatalogItem item, int delta) {
    setState(() {
      final next = (_qty[item.id] ?? 0) + delta;
      if (next <= 0) {
        _qty.remove(item.id);
      } else {
        _qty[item.id] = next;
      }
    });
  }

  int get _total {
    var sum = 0;
    for (final item in _all) {
      sum += item.harga * (_qty[item.id] ?? 0);
    }
    return sum;
  }

  void _pay() {
    if (_qty.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih terlebih dahulu item')),
      );
      return;
    }
    final lines = _all.where((e) => _qty.containsKey(e.id)).toList();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Invoice'),
        content: SizedBox(
          width: 400,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final e in lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Expanded(child: Text('${e.nama} x${_qty[e.id]}')),
                  Text(rp(e.harga * _qty[e.id]!)),
                ]),
              ),
            const Divider(),
            Row(children: [
              const Expanded(
                child: Text('Total',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              Text(rp(_total),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 12),
            const Text('Simpan sebagai PDF: dikerjakan peserta saat praktik.'),
          ]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _card(CatalogItem item) {
    final q = _qty[item.id] ?? 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.inventory_2_outlined),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                item.nama,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          Text(item.kategori),
          Text(rp(item.harga)),
          const Spacer(),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            IconButton(
              tooltip: 'Kurangi',
              onPressed: q > 0 ? () => _change(item, -1) : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            SizedBox(
              width: 28,
              child: Text('$q',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16)),
            ),
            IconButton(
              tooltip: 'Tambah',
              onPressed: () => _change(item, 1),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            labelText: 'Cari nama item',
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
      ),
      SwitchListTile(
        dense: true,
        title: const Text('Simulasi koneksi gagal'),
        value: _fail,
        onChanged: (v) {
          _fail = v;
          _reload();
        },
      ),
      Expanded(
        child: FutureBuilder<List<CatalogItem>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.wifi_off, size: 48),
                  const SizedBox(height: 12),
                  const Text('Gagal memuat data. Periksa koneksi.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _reload,
                    child: const Text('Coba lagi'),
                  ),
                ]),
              );
            }
            _all = snap.data!;
            final q = _query.toLowerCase();
            final items =
                _all.where((e) => e.nama.toLowerCase().contains(q)).toList();
            if (items.isEmpty) {
              return const Center(child: Text('Item tidak ditemukan'));
            }
            return GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 300,
                mainAxisExtent: 190,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: items.length,
              itemBuilder: (context, i) => _card(items[i]),
            );
          },
        ),
      ),
      Material(
        elevation: 8,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(
              child: Text('Total: ${rp(_total)}',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            FilledButton(onPressed: _pay, child: const Text('Bayar Sekarang')),
          ]),
        ),
      ),
    ]);
  }
}

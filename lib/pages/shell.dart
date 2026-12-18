import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/store.dart';
import 'books_page.dart';
import 'catalog_page.dart';
import 'log_page.dart';

class _Dest {
  final String label;
  final IconData icon;
  final Widget page;
  const _Dest(this.label, this.icon, this.page);
}

/// Kerangka setelah login. Menu mengikuti role; layar lebar memakai
/// NavigationRail (desktop), layar sempit memakai NavigationBar (mobile).
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;

  List<_Dest> _destinations(Role role) {
    const katalog = _Dest('Katalog', Icons.storefront_outlined, CatalogPage());
    switch (role) {
      case Role.admin:
        return const [
          _Dest('Log Activity', Icons.history, LogPage()),
          katalog,
        ];
      case Role.gudang:
        return const [
          _Dest('Kelola Buku', Icons.menu_book_outlined, BooksPage()),
          katalog,
        ];
      case Role.kasir:
        return const [
          _Dest('Transaksi', Icons.point_of_sale, _KasirPlaceholder()),
          katalog,
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = store.current!;
    final dests = _destinations(user.role);
    if (_i >= dests.length) _i = 0;

    return LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth >= 800;
      final body = dests[_i].page;
      return Scaffold(
        appBar: AppBar(
          title: Text('TokoKu · ${user.username} (${user.role.name})'),
          actions: [
            TextButton.icon(
              onPressed: store.logout,
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: wide
            ? Row(children: [
                NavigationRail(
                  selectedIndex: _i,
                  onDestinationSelected: (v) => setState(() => _i = v),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final d in dests)
                      NavigationRailDestination(
                        icon: Icon(d.icon),
                        label: Text(d.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ])
            : body,
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: _i,
                onDestinationSelected: (v) => setState(() => _i = v),
                destinations: [
                  for (final d in dests)
                    NavigationDestination(icon: Icon(d.icon), label: d.label),
                ],
              ),
      );
    });
  }
}

class _KasirPlaceholder extends StatelessWidget {
  const _KasirPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Kelola Transaksi\n(dikerjakan peserta saat praktik)',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 20),
      ),
    );
  }
}

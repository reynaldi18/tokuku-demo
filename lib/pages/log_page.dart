import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/store.dart';

/// Halaman admin: riwayat login dan logout (tbl_log pada soal lomba).
class LogPage extends StatelessWidget {
  const LogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final logs = store.logs.reversed.toList();
        if (logs.isEmpty) {
          return const Center(child: Text('Belum ada aktivitas'));
        }
        return ListView.separated(
          itemCount: logs.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final l = logs[i];
            final t = l.waktu;
            return ListTile(
              leading: Icon(l.aksi == 'Login' ? Icons.login : Icons.logout),
              title: Text('${l.username} · ${l.aksi}'),
              subtitle: Text(
                  '${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}:${two(t.second)}'),
            );
          },
        );
      },
    );
  }
}

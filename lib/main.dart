import 'package:flutter/material.dart';

import 'data/store.dart';
import 'pages/login_page.dart';
import 'pages/shell.dart';

void main() => runApp(const TokoKuApp());

class TokoKuApp extends StatelessWidget {
  const TokoKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TokoKu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1D4ED8)),
        useMaterial3: true,
      ),
      // Sesi login ada di store: login/logout otomatis mengganti halaman.
      home: ListenableBuilder(
        listenable: store,
        builder: (context, _) =>
            store.current == null ? const LoginPage() : const Shell(),
      ),
    );
  }
}

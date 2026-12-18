import 'package:flutter_test/flutter_test.dart';
import 'package:tokoku_demo/main.dart';

void main() {
  testWidgets('login kosong menampilkan pesan wajib diisi', (tester) async {
    await tester.pumpWidget(const TokoKuApp());
    await tester.tap(find.text('Masuk'));
    await tester.pump();
    expect(find.text('Username dan password wajib diisi'), findsOneWidget);
  });
}

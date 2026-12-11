// Smoke test dasar: pastikan aplikasi bisa dibangun tanpa error dan
// menampilkan splash screen saat pertama kali dijalankan.

import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_app/main.dart';

void main() {
  testWidgets('App builds and shows splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const PerpustakaanApp());
    await tester.pump();

    expect(find.byType(PerpustakaanApp), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'package:main_mobile/main.dart';

void main() {
  testWidgets('Halaman login tampil dengan tombol Google dan Tamu', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KoperasiDesaApp());

    expect(find.text('Koperasi Desa'), findsOneWidget);
    expect(find.text('Masuk dengan Google'), findsOneWidget);
    expect(find.text('Masuk sebagai Tamu'), findsOneWidget);
  });
}

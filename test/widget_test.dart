import 'package:flutter_test/flutter_test.dart';

import 'package:main_mobile/main.dart';

void main() {
  testWidgets('Halaman login tampil dengan form dan tombol Google', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KoperasiDesaApp());

    expect(find.text('Koperasi Desa'), findsOneWidget);
    expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Sign in with Google'), findsOneWidget);
    expect(find.text('Lewati, masuk sebagai tamu'), findsOneWidget);
  });
}

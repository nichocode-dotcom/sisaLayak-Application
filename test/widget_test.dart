import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/main.dart';

void main() {
  testWidgets('Splash screen opens login as the dashboard gate', (
    tester,
  ) async {
    await tester.pumpWidget(const SisaLayakApp());
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke SisaLayak'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Kata sandi'), findsOneWidget);
    expect(
      find.text('Mode pratinjau UI. Form belum memeriksa akun.'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Logo SisaLayak'), findsOneWidget);

    await tester.tap(find.text('Masuk'));
    await tester.pump();
    expect(find.text('Masukkan alamat email yang valid.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'buyer@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
      isTrue,
    );
    await tester.tap(find.byTooltip('Tampilkan kata sandi'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
      isFalse,
    );

    await tester.ensureVisible(find.text('Masuk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.text('Paket di sekitar'), findsOneWidget);
    expect(find.text('4 paket'), findsOneWidget);

    await tester.tap(find.text('Roti & Kue'));
    await tester.pumpAndSettle();
    expect(find.text('1 paket'), findsOneWidget);
    await tester.tap(find.text('Semua'));
    await tester.pumpAndSettle();
    expect(find.text('4 paket'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -420));
    await tester.pumpAndSettle();
    expect(find.text('Paket Roti Sore Isi 4'), findsOneWidget);

    await tester.tap(find.text('Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Aktif'), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('12 Paket Diselamatkan'), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:sisa_layak_app/main.dart';

void main() {
  testWidgets('Splash screen shows SisaLayak branding and logo', (
    tester,
  ) async {
    await tester.pumpWidget(const SisaLayakApp());
    await tester.pumpAndSettle();

    expect(find.text('SisaLayak'), findsOneWidget);
    expect(find.text('Makanan baik, jangan sampai terbuang.'), findsOneWidget);
    expect(find.bySemanticsLabel('Logo SisaLayak'), findsOneWidget);
  });
}

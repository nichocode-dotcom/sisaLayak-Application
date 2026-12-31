import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/features/auth/data/auth_repository.dart';
import 'package:sisa_layak_app/features/auth/presentation/login_screen.dart';
import 'package:sisa_layak_app/features/merchant_scan/data/merchant_orders_repository.dart';
import 'package:sisa_layak_app/features/merchant_scan/domain/merchant_order.dart';
import 'package:sisa_layak_app/features/merchant_store/data/merchant_store_repository.dart';
import 'package:sisa_layak_app/features/merchant_store/domain/merchant_bundle.dart';
import 'package:sisa_layak_app/features/merchant_store/domain/merchant_store.dart';
import 'package:sisa_layak_app/features/merchant_store/presentation/merchant_dashboard_screen.dart';
import 'package:sisa_layak_app/main.dart';

class _FailingMerchantStoreRepository implements MerchantStoreRepository {
  @override
  Future<MerchantStore?> fetchStore() async => throw Exception('offline');

  @override
  Future<List<MerchantBundle>> fetchBundles() async =>
      throw Exception('offline');

  @override
  Future<MerchantDailySummary> fetchDailySummary() async =>
      throw Exception('offline');

  @override
  Future<MerchantStore> saveStore({
    required String storeName,
    required String address,
    required double latitude,
    required double longitude,
    required String closeTime,
    required bool isOpen,
  }) => throw UnimplementedError();

  @override
  Future<MerchantStore> setStoreOpen(bool isOpen) => throw UnimplementedError();

  @override
  Future<MerchantBundle> createBundle(MerchantBundleInput input) =>
      throw UnimplementedError();

  @override
  Future<MerchantBundle> updateBundle({
    required String bundleId,
    required MerchantBundleInput input,
  }) => throw UnimplementedError();

  @override
  Future<MerchantBundle> updateBundleStock({
    required String bundleId,
    required int stockAvailable,
  }) => throw UnimplementedError();

  @override
  Future<MerchantBundle> setBundleActive({
    required String bundleId,
    required bool isActive,
  }) => throw UnimplementedError();
}

class _FailingMerchantOrdersRepository implements MerchantOrdersRepository {
  @override
  Future<List<MerchantOrder>> fetchMerchantOrders() async =>
      throw Exception('offline');

  @override
  Future<QrVerificationResult> verifyPickupCode(String code) =>
      throw UnimplementedError();
}

void main() {
  setUp(() {
    DummyAuthRepository.instance.resetForTesting();
    DummyMerchantStoreRepository.instance.resetForTesting();
    DummyMerchantOrdersRepository.instance.resetForTesting();
  });

  testWidgets('Splash screen opens unified login and routes buyer credentials', (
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
    expect(find.bySemanticsLabel('Logo SisaLayak'), findsOneWidget);

    await tester.tap(find.text('Masuk'));
    await tester.pump();
    expect(find.text('Masukkan alamat email yang valid.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);

    // Wrong credentials show uniform error message.
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'unknown@sisalayak.id',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'salah123');
    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);

    // Buyer credentials route to buyer dashboard.
    await tester.enterText(
      find.byType(TextFormField).at(0),
      DummyAuthRepository.previewBuyerEmail,
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      DummyAuthRepository.previewBuyerPassword,
    );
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

  testWidgets('Merchant Module 1 full interactive flow', (tester) async {
    // Use narrow mobile viewport to confirm zero horizontal overflow.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.enterText(
      find.byType(TextFormField).at(0),
      DummyAuthRepository.previewMerchantEmail,
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      DummyAuthRepository.previewMerchantPassword,
    );
    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // Beranda Gerai loads with store operational card and summary.
    expect(find.text('Beranda Gerai'), findsOneWidget);
    expect(find.text('Toko Roti Hangat'), findsOneWidget);
    expect(find.text('Gerai Buka'), findsOneWidget);

    // Toggle store status open -> closed.
    await tester.tap(find.byType(Switch).first);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Gerai Tutup'), findsOneWidget);

    // Edit Store Profile via Profil tab and verify updated store name on Home.
    await tester.tap(find.text('Ubah profil & jam tutup'));
    await tester.pumpAndSettle();
    expect(find.text('Profil Gerai'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Toko Roti Hangat Sleman',
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Profil Gerai'));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    // Switch back to Gerai tab and confirm updated name.
    await tester.tap(find.text('Gerai'));
    await tester.pumpAndSettle();
    expect(find.text('Toko Roti Hangat Sleman'), findsOneWidget);

    // Switch to Kelola Paket tab.
    await tester.tap(find.text('Paket'));
    await tester.pumpAndSettle();
    expect(find.text('3 paket'), findsOneWidget);

    // Filter Nonaktif -> 1 paket, back to Semua -> 3 paket.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Nonaktif'));
    await tester.pumpAndSettle();
    expect(find.text('1 paket'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Semua'));
    await tester.pumpAndSettle();
    expect(find.text('3 paket'), findsOneWidget);

    // Adjust stock using quick stepper.
    await tester.tap(find.byTooltip('Tambah stok Paket Roti Sore Isi 4'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Kuota 4 / 5'), findsOneWidget);

    // Open Create Bundle Form and validate discounted_price < original_price.
    await tester.tap(find.text('Tambah Paket Baru'));
    await tester.pumpAndSettle();
    expect(find.text('Tambah Paket Baru'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Paket Donat Kentang Isi 4',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Donat gula halus dan cokelat.',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '20000');
    await tester.enterText(find.byType(TextFormField).at(3), '25000');

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tayangkan Paket'));
    await tester.pump();
    expect(find.text('Harus lebih murah dari harga asli.'), findsOneWidget);

    // Fix discounted price and submit valid bundle.
    await tester.enterText(find.byType(TextFormField).at(3), '10000');
    await tester.pump();
    expect(find.textContaining('Diskon 50%'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tayangkan Paket'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('4 paket'), findsOneWidget);
    expect(find.text('Paket Donat Kentang Isi 4'), findsOneWidget);
  });

  testWidgets('Merchant dashboard shows error view with retry on failure', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MerchantDashboardScreen(
          repository: _FailingMerchantStoreRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Data gerai gagal dimuat'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });

  testWidgets('Merchant Module 2 orders and QR verification edge cases', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(home: MerchantDashboardScreen()),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // Open Pesanan tab -> shows 2 pending orders.
    await tester.tap(find.text('Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Menunggu (2)'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);

    // Tap Verifikasi Pengambilan -> jumps to Pindai tab.
    await tester.tap(find.text('Verifikasi Pengambilan').first);
    await tester.pumpAndSettle();
    expect(find.text('Input kode pengambilan manual'), findsOneWidget);

    // 1) Valid pickup code A7K9M2 -> 200 OK dialog.
    await tester.enterText(find.byType(TextFormField).first, 'a7k9m2');
    await tester.drag(find.byType(ListView).first, const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verifikasi Kode'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Pengambilan Terverifikasi'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('Rp18.000'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Selesai'));
    await tester.pumpAndSettle();

    // 2) Re-submitting same code A7K9M2 -> 409 CONFLICT.
    await tester.enterText(find.byType(TextFormField).first, 'A7K9M2');
    await tester.tap(find.text('Verifikasi Kode'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('409 CONFLICT'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Tutup'));
    await tester.pumpAndSettle();

    // 3) Expired code E5T2W9 -> 410 GONE.
    await tester.enterText(find.byType(TextFormField).first, 'E5T2W9');
    await tester.tap(find.text('Verifikasi Kode'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('410 GONE'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Tutup'));
    await tester.pumpAndSettle();

    // 4) Foreign store code OTHER1 -> 403 FORBIDDEN.
    await tester.enterText(find.byType(TextFormField).first, 'OTHER1');
    await tester.tap(find.text('Verifikasi Kode'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('403 FORBIDDEN'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Tutup'));
    await tester.pumpAndSettle();

    // 5) Unknown code ZZZZ99 -> 404 NOT_FOUND.
    await tester.enterText(find.byType(TextFormField).first, 'ZZZZ99');
    await tester.tap(find.text('Verifikasi Kode'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('404 NOT_FOUND'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Tutup'));
    await tester.pumpAndSettle();

    // Back to Pesanan tab -> pending count dropped from 2 to 1.
    await tester.tap(find.text('Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Menunggu (1)'), findsOneWidget);
  });

  testWidgets('Merchant orders tab shows error view with retry on failure', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MerchantDashboardScreen(
          ordersRepository: _FailingMerchantOrdersRepository(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Data gerai gagal dimuat'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });

  testWidgets('Registering as Penjual UMKM routes to merchant dashboard', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Buat akun SisaLayak'), findsOneWidget);

    await tester.tap(find.text('Penjual UMKM'));
    await tester.pump();

    await tester.enterText(find.byType(TextFormField).at(0), 'Warung Bu Ani');
    await tester.enterText(find.byType(TextFormField).at(1), 'ani@warung.id');
    await tester.enterText(find.byType(TextFormField).at(2), '081345678901');
    await tester.enterText(find.byType(TextFormField).at(3), 'rahasia123');
    await tester.enterText(find.byType(TextFormField).at(4), 'rahasia123');

    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Beranda Gerai'), findsOneWidget);
  });
}

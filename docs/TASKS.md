# Progres Implementasi SisaLayak

Dokumen ini mencatat status pekerjaan MVP sesuai `AGENTS.md`, `PRD.md`, dan kontrak API.

## Fondasi aplikasi

- [x] Splash screen dengan logo dan dukungan pengurangan animasi.
- [x] Splash screen mengarahkan pengguna ke halaman login.
- [x] Fondasi `lib/core/` (token warna, utilitas format Rupiah/waktu/jarak, dan floating `AppSnackbar` global) serta penyelarasan enum domain dengan `docs/SCHEMASQL.md`.
- [x] Halaman Login terpadu (1 pintu berbasis kredensial) dan Registrasi dengan pemilihan peran Pembeli / Penjual UMKM (`DummyAuthRepository`).
- [x] Routing peran otomatis ke Dashboard Pembeli (`DashboardScreen`) atau Dashboard Penjual (`MerchantDashboardScreen`).
- [x] UI Pembeli lengkap: Jelajah (pencarian, filter kategori, pemilih lokasi, 4 state), Rincian Paket, Pesanan (Aktif & Riwayat), Tiket Pengambilan QR, dan Profil.
- [ ] Pemulihan sesi lokal (`flutter_secure_storage`) dan autentikasi backend nyata (ditunda sampai integrasi backend).

## Fitur MVP

- [x] UI Modul 1 Penjual (`merchant_store`): Beranda Gerai (sakelar buka/tutup & ringkasan pratinjau), Pengaturan Profil Gerai, Kelola Paket (filter status, ubah stok cepat, aktif/nonaktif, 4 state), dan Formulir Tambah/Edit Paket.
- [x] UI Modul 2 Penjual (`merchant_scan`): Pesanan Masuk (Menunggu & Riwayat, 4 state), Pemindai QR (simulasi skenario pratinjau), input manual kode 6 karakter, dan dialog konfirmasi hasil validasi (200, 403, 404, 409, 410).
- [ ] Integrasi paket terkunci (`flutter_riverpod`, `qr_flutter`, `mobile_scanner`, `image_picker`, `geolocator`, `flutter_map`) dan koneksi backend/API nyata.
- [ ] Pemesanan atomik, pembatalan, dan validasi QR terhubung ke RPC database.
- [ ] Pengujian integrasi dua peran dan kasus stok bersamaan (`409 Conflict`).

## Catatan integrasi

- Kontrak data: `docs/REST-API.md`.
- Skema dan RPC atomik: `docs/SCHEMASQL.md`.
- Seluruh UI MVP (Pembeli dan Penjual) selesai dibangun dan siap masuk ke tahap pemasangan paket terkunci & integrasi backend.
- Kredensial pratinjau UI lokal (`DummyAuthRepository`):
  - Pembeli (`buyer`): `pembeli@sisalayak.id` / `pembeli123`
  - Penjual UMKM (`merchant`): `penjual@sisalayak.id` / `penjual123`
- Kode pengambilan pratinjau (`DummyMerchantOrdersRepository`):
  - Valid (`200 OK`): `A7K9M2` atau `D3N6P8`
  - Sudah dipakai (`409 CONFLICT`): `B4P8X1`
  - Dibatalkan (`409 CONFLICT`): `C9L3Q5`
  - Kedaluwarsa (`410 GONE`): `E5T2W9`
  - Bukan milik gerai (`403 FORBIDDEN`): `OTHER1`

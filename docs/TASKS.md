# Progres Implementasi SisaLayak

Dokumen ini mencatat status pekerjaan MVP sesuai `AGENTS.md`, `PRD.md`, dan kontrak API.

## Fondasi aplikasi

- [x] Splash screen dengan logo dan dukungan pengurangan animasi.
- [x] Splash screen mengarahkan pengguna ke halaman login.
- [x] Form login pratinjau dengan validasi lokal dan navigasi ke dashboard pembeli.
- [x] Dashboard pembeli dengan navigasi bawah Jelajah, Pesanan, dan Profil.
- [x] Empty state katalog serta placeholder untuk tab Pesanan dan Profil.
- [ ] Registrasi dan pemulihan sesi saat aplikasi dibuka.
- [ ] Autentikasi backend dan dashboard yang terhubung ke data nyata (ditunda sampai UI selesai).

## Fitur MVP

- [ ] Profil gerai dan CRUD paket penjual.
- [ ] Katalog pembeli, pencarian, filter, dan lokasi.
- [ ] Pemesanan atomik, pembatalan, dan tiket QR.
- [ ] Pemindai QR/kode pengambilan dan riwayat pesanan.
- [ ] Pengujian integrasi dua peran dan kasus stok bersamaan.

## Catatan integrasi

- Kontrak data: `docs/REST-API.md`.
- Skema dan RPC atomik: `docs/SCHEMASQL.md`.
- Integrasi database, API, dan autentikasi ditunda sampai rancangan UI disepakati.
- Login saat ini hanya memvalidasi format input dan membuka pratinjau dashboard; bukan autentikasi akun.

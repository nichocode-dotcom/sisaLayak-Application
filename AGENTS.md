# AGENTS.md — Panduan Pengembangan SisaLayak

Berkas ini adalah aturan wajib yang harus dibaca dan dipatuhi oleh agen AI sebelum menulis, mengubah, atau menghapus kode pada proyek **SisaLayak**.

## 1. Ringkasan Proyek
**SisaLayak** adalah aplikasi mobile berbasis Flutter yang menghubungkan UMKM kuliner dengan pembeli untuk menjual paket makanan berlebih yang masih layak konsumsi dengan harga diskon sebelum jam tutup gerai, dilengkapi filter geolokasi, manajemen stok real-time atomik, dan verifikasi pengambilan mandiri berbasis kode QR.

## 2. Teknologi dan Paket yang Dikunci
Jangan memasang atau mengganti paket di luar daftar ini tanpa persetujuan eksplisit pengembang:
- **Framework:** Flutter (Dart SDK >= 3.x)
- **Backend / API:** Supabase (`supabase_flutter`) atau REST API mandiri dengan `dio`
- **State Management:** `flutter_riverpod`
- **Lokasi & Peta:** `geolocator` dan `flutter_map` (OpenStreetMap)
- **Kode QR & Media:** `qr_flutter`, `mobile_scanner`, dan `image_picker`
- **Penyimpanan Aman:** `flutter_secure_storage`

## 3. Batasan Ruang Lingkup (MVP V1)
Dilarang membuat kode, tabel, atau abstraksi untuk fitur di luar cakupan MVP berikut:
- **Tidak ada** integrasi payment gateway asli (pembayaran menggunakan skema `PAY_AT_STORE` di lokasi gerai).
- **Tidak ada** layanan kurir/pengantaran daring.
- **Tidak ada** fitur forum/komunitas, sistem poin loyalitas kompleks, atau kalkulasi emisi CO2.

## 4. Arsitektur dan Struktur Direktori
Gunakan pola *feature-first* dan *Repository Pattern*. Dilarang memanggil HTTP client atau kueri database langsung dari dalam file widget UI:
- `lib/core/` — Konstanta, tema, klien jaringan, dan utilitas format (Rupiah, Haversine, tanggal).
- `lib/features/<nama_fitur>/data/` — DTO, Data Source, dan implementasi Repository.
- `lib/features/<nama_fitur>/domain/` — Model entitas murni.
- `lib/features/<nama_fitur>/presentation/` — Screen, Widget, Controller/Notifier, dan State.

Daftar fitur utama: `auth`, `buyer_explore`, `orders`, `merchant_store`, dan `merchant_scan`.

## 5. Aturan Konsistensi Data dan Keamanan
- Seluruh nama tabel, kolom, dan tipe enum **wajib** mengacu pada `docs/schema.sql`.
- Seluruh nama kunci JSON, path endpoint, dan kode status HTTP **wajib** mengacu pada `docs/api-contract.md`.
- Operasi pemesanan, pembatalan, dan verifikasi QR **wajib** menggunakan fungsi RPC atomik/transaksi database untuk mencegah *race condition* (stok negatif atau pemindaian ganda).
- Jangan menuliskan URL rahasia, API key, atau kredensial langsung di dalam kode (`hardcoded`). Gunakan variabel lingkungan dari `.env`.

## 6. Konvensi Kode dan Bahasa
- Penamaan file menggunakan `snake_case.dart`, kelas menggunakan `PascalCase`, variabel/fungsi menggunakan `camelCase`.
- Seluruh penamaan kode, model, dan komentar teknis menggunakan **Bahasa Inggris**.
- Seluruh teks antarmuka (UI) yang dilihat pengguna menggunakan **Bahasa Indonesia**.
- Setiap layar yang mengambil data asinkron wajib menangani 4 kondisi: *loading*, *empty*, *error* (dengan tombol coba ulang), dan *data*.
- Pecah widget yang terlalu panjang menjadi komponen kecil yang dapat digunakan ulang.

## 7. Verifikasi Sebelum Selesai
Setiap kali menyelesaikan perubahan kode pada satu modul:
1. Jalankan `flutter analyze` dan pastikan tidak ada error maupun warning baru.
2. Pastikan perubahan selaras dengan progres pada `docs/TASKS.md`.
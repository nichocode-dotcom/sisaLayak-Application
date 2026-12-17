# Product Requirements Document: SisaLayak

SisaLayak adalah platform mobile berbasis Flutter yang menghubungkan pelaku UMKM kuliner dengan pembeli untuk menjual paket makanan berlebih yang masih layak konsumsi menjelang jam tutup gerai melalui harga diskon dan mekanisme pengambilan mandiri berbasis kode QR.

| Atribut Dokumen | Keterangan |
| --- | --- |
| **Nama Produk** | SisaLayak |
| **Jenis Proyek** | Aplikasi Mobile Praktikum Mobile Web Service |
| **Platform Klien** | Android dan iOS berbasis Flutter |
| **Rekomendasi Backend** | Supabase PostgreSQL, Auth, Storage, dan Edge/RPC API atau REST API mandiri berbasis Node.js/Laravel |
| **Peran Pengguna** | Pembeli dan Penjual UMKM |
| **Versi Dokumen** | 1.0, Tahap Perancangan MVP |
| **Tanggal Dokumen** | 17 Desember 2026 |

---

## 1. Latar Belakang, Tujuan, dan Metrik Keberhasilan

### Masalah Utama

Banyak toko roti, kafe, katering, dan warung makan menyisakan makanan segar yang tidak terjual saat menjelang waktu tutup operasional. Makanan tersebut tetap layak konsumsi, tetapi berisiko terbuang dan menimbulkan kerugian modal harian bagi pemilik usaha. Di sisi lain, pelajar, mahasiswa, dan pekerja dengan anggaran terbatas mencari pilihan makan yang terjangkau tanpa mengorbankan kualitas.

### Tujuan Produk

- Membantu UMKM kuliner memulihkan sebagian biaya produksi dari stok berlebih yang sebelumnya berpotensi terbuang.
- Memberikan akses makanan layak konsumsi dengan potongan harga minimal 30% hingga 70% dari harga normal bagi pembeli di sekitar lokasi gerai.
- Membuktikan implementasi web service nyata melalui autentikasi peran ganda, filter geolokasi, transaksi atomik pencegah pemesanan ganda, dan validasi tiket kode QR sekali pakai.

### Indikator Keberhasilan MVP

- Seluruh alur transaksi dari penjual mengunggah paket hingga pemindaian kode QR berhasil dijalankan secara utuh tanpa galat pada minimal 2 perangkat berbeda.
- Sistem menolak pemesanan berlebih secara konsisten saat 2 pengguna menekan tombol pesan untuk 1 stok tersisa pada waktu bersamaan dengan respons status konflik `409`.
- Waktu muat daftar paket terdekat maksimal 2 detik pada koneksi seluler standar dengan data pengujian minimal 10 gerai dan 25 paket makanan.

---

## 2. Persona Pengguna dan Skenario Utama

| Persona | Profil dan Konteks | Kebutuhan Utama |
| --- | --- | --- |
| **Pembeli** | Mahasiswa atau pekerja muda di area perkotaan padat yang peka terhadap harga makan harian | Menemukan makanan murah terdekat yang masih tersedia, mengetahui batas waktu pengambilan, dan bertransaksi cepat tanpa antre lama |
| **Penjual UMKM** | Pemilik atau kasir toko roti, warung nasi, maupun kafe skala kecil | Mengunggah sisa stok hanya dalam hitungan detik menjelang tutup toko serta memverifikasi pengambilan pembeli tanpa pencatatan manual |

### Skenario Alur Utama End-to-End

1. Penjual membuka aplikasi pada sore atau malam hari, mengunggah foto paket roti berlebih dengan harga asli Rp40.000, harga diskon Rp18.000, kuota 5 paket, serta batas pengambilan pukul 20.00–21.30.
2. Pembeli membuka aplikasi, mengizinkan akses GPS, menyaring paket dalam radius terdekat, membaca rincian isi dan waktu ambil, lalu memesan 1 paket.
3. Web service memvalidasi stok secara atomik, mengurangi stok tersisa dari 5 menjadi 4, mencatat transaksi baru, lalu menghasilkan kode QR unik beserta kode alfanumerik cadangan 6 karakter.
4. Pembeli datang ke lokasi gerai sebelum pukul 21.30 dan menunjukkan layar tiket kode QR kepada kasir.
5. Penjual memindai kode QR melalui kamera aplikasi untuk mengonfirmasi kepemilikan pesanan, menyelesaikan transaksi, dan memindahkan pesanan ke riwayat selesai.

---

## 3. Cakupan Fitur dan Prioritas Rilis

Pengelompokan menggunakan prioritas MoSCoW agar cakupan pengerjaan tetap realistis untuk jadwal praktikum.

| Prioritas | Fitur | Alasan Penetapan |
| --- | --- | --- |
| **Must-Have** | Autentikasi email dengan pemilihan peran Pembeli atau Penjual | Fondasi pemisahan hak akses endpoint API |
| **Must-Have** | Profil gerai penjual dengan koordinat lokasi dan jam tutup | Syarat utama penyaringan jarak berbasis GPS |
| **Must-Have** | CRUD paket makanan berlebih disertai unggah foto dan batas waktu ambil | Inti layanan data web service sisi penjual |
| **Must-Have** | Katalog pembeli dengan pencarian, filter kategori, dan pengurutan jarak terdekat | Menyelesaikan kebutuhan penemuan makanan secara cepat |
| **Must-Have** | Pemesanan atomik dengan pengurangan stok real-time | Menjaga integritas data saat transaksi bersamaan |
| **Must-Have** | Tiket kode QR pembeli dan pemindai validasi penjual plus kode manual | Bukti serah terima fisik yang aman dan mudah didemokan |
| **Must-Have** | Pembatalan pesanan oleh pembeli sebelum batas ambil dan pengembalian stok otomatis | Menjaga akurasi ketersediaan paket |
| **Should-Have** | Peta interaktif lokasi gerai menggunakan pin penanda | Meningkatkan kejelasan visual lokasi pengambilan |
| **Should-Have** | Rekap penjualan sederhana untuk penjual mencakup jumlah paket terjual dan total pendapatan | Memberikan nilai tambah analitik bagi UMKM |
| **Should-Have** | Penanda status kedaluwarsa otomatis bagi pesanan yang tidak diambil melewati batas waktu | Menutup celah kasus tepi operasional |
| **Won't-Have V1** | Integrasi gerbang pembayaran asli seperti transfer otomatis dan dompet elektronik nyata | Berisiko memicu hambatan izin produksi; digantikan metode bayar di tempat saat pengambilan atau simulasi lunas |
| **Won't-Have V1** | Layanan kurir pengantaran daring | Mengaburkan fokus efisiensi biaya dan konsep pengambilan mandiri |

---

## 4. Kebutuhan Fungsional

| ID | Modul | Deskripsi Kebutuhan | Kriteria Penerimaan |
| --- | --- | --- | --- |
| **FR-01** | Autentikasi | Pengguna dapat mendaftar, masuk, dan keluar menggunakan email serta kata sandi | Token autentikasi tersimpan aman di perangkat dan peran pengguna mengarahkan navigasi otomatis ke beranda Pembeli atau Penjual |
| **FR-02** | Profil Gerai | Penjual dapat mengatur nama usaha, alamat, koordinat GPS, nomor kontak, dan status buka atau tutup | Gerai dengan status tutup tidak menampilkan paket aktif pada katalog pembeli |
| **FR-03** | Kelola Paket | Penjual dapat membuat, mengubah stok, dan menonaktifkan paket makanan | Harga diskon wajib lebih rendah dari harga asli dan waktu selesai ambil wajib lebih akhir dari waktu mulai |
| **FR-04** | Unggah Gambar | Penjual dapat memilih foto makanan dari kamera atau galeri | Berkas terkompresi maksimal 2 MB, tersimpan di penyimpanan awan, dan URL publik tercatat pada basis data |
| **FR-05** | Katalog Lokasi | Pembeli melihat daftar paket aktif yang disaring berdasarkan koordinat GPS dan radius jarak | Sistem menampilkan jarak dalam kilometer, sisa stok, dan hitung mundur waktu pengambilan |
| **FR-06** | Pencarian dan Filter | Pembeli dapat mencari nama paket atau toko dan menyaring kategori Roti dan Kue, Nasi dan Lauk, Minuman, serta Jajanan Pasar | Daftar diperbarui dari web service sesuai parameter kueri yang dipilih |
| **FR-07** | Pemesanan Atomik | Pembeli memesan 1 hingga stok tersedia dari satu paket aktif | Server memverifikasi stok dalam satu transaksi basis data; pesanan gagal jika stok habis atau melewati jam pengambilan |
| **FR-08** | Tiket Kode QR | Sistem menampilkan kode QR unik dan kode alfanumerik cadangan pada layar rincian pesanan | Token tidak mudah ditebak, terkait tunggal dengan satu ID pesanan, dan hanya tampil untuk pembeli pemilik pesanan |
| **FR-09** | Validasi Pengambilan | Penjual memindai kode QR atau memasukkan kode 6 karakter untuk menyelesaikan pesanan | Status berubah menjadi selesai hanya jika token valid, milik gerai penjual terkait, berstatus aktif, dan belum melewati batas waktu |
| **FR-10** | Pembatalan | Pembeli dapat membatalkan pesanan aktif sebelum transaksi divalidasi | Status berubah menjadi batal dan jumlah stok paket otomatis bertambah kembali sesuai kuantitas pesanan |
| **FR-11** | Riwayat Pesanan | Kedua peran dapat memantau tab pesanan aktif, selesai, dan batal atau kedaluwarsa | Pembaruan status tersinkronisasi segera setelah validasi atau pembatalan berhasil |

---

## 5. Kebutuhan Non-Fungsional

- **Konsistensi Data:** Kolom `stock_available` menggunakan batasan basis data minimal 0 sehingga tidak mungkin bernilai negatif akibat akses bersamaan.
- **Keamanan Akses:** Seluruh endpoint privat mewajibkan token autentikasi JWT valid. Pembeli hanya dapat membaca pesanan miliknya sendiri, sedangkan penjual hanya dapat mengelola paket serta memvalidasi kode QR milik gerai yang berada di bawah akunnya.
- **Performa Klien:** Daftar gambar memakai pemuatan bertahap dan cache memori agar perpindahan halaman tetap lancar pada perangkat kelas menengah.
- **Toleransi Jaringan:** Aplikasi menyediakan indikator muat, tampilan kosong yang informatif, serta tombol coba ulang saat permintaan HTTP mengalami timeout atau perangkat kehilangan koneksi.
- **Kejelasan Antarmuka:** Ukuran teks harga, status stok, dan tombol utama memenuhi kontras keterbacaan tinggi, terutama pada layar tiket kode QR agar mudah dipindai kamera kasir dalam pencahayaan ruang redup.

---

## 6. Arsitektur Antarmuka dan Alur Layar

Referensi beranda aplikasi Surplus di atas menjadi acuan tata letak sisi pembeli pada SisaLayak. Untuk menjaga fokus cakupan praktikum, SisaLayak menyederhanakan kisi kategori yang pada referensi mencakup delapan jenis barang menjadi empat kategori kuliner khusus, meniadakan tab Forum pada navigasi bawah sehingga menyisakan tiga tab utama yaitu Jelajah, Pesanan, dan Profil, serta mengganti banner diskon umum dengan daftar paket terdekat yang memuat indikator sisa stok dan waktu pengambilan.

### Daftar Layar Pembeli

- **Masuk dan Daftar:** Pemilihan peran saat registrasi serta akses masuk standar.
- **Jelajah:** Kartu lokasi aktif saat ini, bilah pencarian, filter kategori makanan, toggle tampilan daftar atau peta, dan kartu paket berlebih.
- **Rincian Paket:** Foto ukuran besar, rincian isi paket, harga coret dibanding harga diskon, peta mini lokasi gerai, pemilih jumlah pesanan, dan tombol pesan sekarang.
- **Pesanan:** Dua sub-tab yaitu Aktif dan Riwayat lengkap dengan lencana status transaksi.
- **Tiket Pengambilan QR:** Kartu digital berisi kode QR, kode cadangan, tombol arahkan ke peta, tombol hubungi gerai, dan rincian batas waktu ambil.
- **Profil:** Ringkasan jumlah paket yang berhasil diselamatkan, pengaturan alamat default, dan tombol keluar.

Desain kartu voucher digital di atas memperlihatkan komponen krusial untuk layar Tiket Pengambilan QR pada SisaLayak. Kode QR diletakkan di area tengah dengan kontras putih terang agar cepat terbaca pemindai kamera, diikuti kolom kode alfanumerik cadangan sebagai opsi verifikasi manual, dua tombol tindakan cepat untuk menghubungi toko dan membuka rute peta, serta blok ketentuan batas jam pengambilan di bagian bawah.

### Daftar Layar Penjual

- **Beranda Gerai:** Status sakelar buka atau tutup toko, ringkasan pesanan aktif hari ini, dan total paket terjual.
- **Kelola Paket:** Daftar seluruh paket milik gerai dengan tombol tambah paket baru, ubah kuota stok, dan nonaktifkan paket.
- **Formulir Paket:** Unggah foto, input nama, deskripsi, kategori, harga asli, harga diskon, jumlah stok, serta pemilih rentang jam ambil.
- **Pesanan Masuk:** Daftar tiket pembeli berstatus menunggu pengambilan lengkap dengan pintasan ke layar pemindai.
- **Pemindai QR:** Tampilan kamera langsung untuk membaca kode QR pembeli disertai kolom input manual kode 6 karakter dan dialog konfirmasi hasil validasi.

---

## 7. Perancangan Basis Data Relasional

Skema berikut dirancang untuk PostgreSQL atau Supabase dengan tipe kunci utama UUID.

| Nama Tabel | Kolom Utama | Tipe dan Batasan Kunci | Keterangan Relasi |
| --- | --- | --- | --- |
| **profiles** | `id`, `full_name`, `phone`, `role`, `created_at` | `id` UUID PK merujuk `auth.users`; `role` ENUM buyer atau merchant | Satu pengguna memiliki satu peran aktif |
| **stores** | `id`, `owner_id`, `store_name`, `address`, `latitude`, `longitude`, `close_time`, `logo_url`, `is_open` | `owner_id` UUID FK ke `profiles.id`; `latitude` dan `longitude` DOUBLE PRECISION | Satu penjual memiliki satu gerai pada cakupan MVP |
| **food_bundles** | `id`, `store_id`, `title`, `category`, `description`, `image_url`, `original_price`, `discounted_price`, `stock_total`, `stock_available`, `pickup_start_at`, `pickup_end_at`, `is_active` | `store_id` UUID FK ke `stores.id`; CHECK `discounted_price` kurang dari `original_price`; CHECK `stock_available` minimal 0 | Satu gerai dapat memiliki banyak paket makanan |
| **orders** | `id`, `buyer_id`, `store_id`, `bundle_id`, `quantity`, `total_price`, `status`, `payment_method`, `qr_token`, `pickup_code`, `expires_at`, `verified_at`, `created_at` | `qr_token` TEXT UNIQUE; `pickup_code` CHAR(6) UNIQUE; `status` ENUM `CONFIRMED`, `COMPLETED`, `CANCELLED`, `EXPIRED` | Menghubungkan satu pembeli, satu gerai, dan satu paket per transaksi |

### Aturan Status Pesanan

- Status awal saat pesanan dibuat pada MVP dengan skema bayar di tempat adalah `CONFIRMED`.
- Transisi valid hanya berjalan dari `CONFIRMED` menuju `COMPLETED` saat dipindai penjual, menuju `CANCELLED` saat dibatalkan pembeli, atau menuju `EXPIRED` saat waktu sistem melewati nilai `expires_at`.
- Pesanan berstatus `COMPLETED`, `CANCELLED`, maupun `EXPIRED` bersifat final dan tidak dapat diubah kembali.

---

## 8. Kontrak Web Service dan REST API

Seluruh endpoint selain autentikasi mewajibkan header `Authorization: Bearer <jwt_token>` dan bertukar data berformat JSON.

| Method | Endpoint | Hak Akses | Fungsi Utama |
| --- | --- | --- | --- |
| **POST** | `/api/v1/auth/register` | Publik | Mendaftarkan akun baru beserta peran Pembeli atau Penjual |
| **POST** | `/api/v1/auth/login` | Publik | Mengautentikasi kredensial dan mengembalikan token JWT |
| **GET** | `/api/v1/me` | Terautentikasi | Mengambil profil pengguna aktif dan data gerai jika berperan penjual |
| **GET** | `/api/v1/bundles` | Pembeli | Memuat daftar paket aktif dengan parameter `lat`, `lng`, `radius`, `category`, dan `search` |
| **GET** | `/api/v1/bundles/:id` | Pembeli | Mengambil rincian lengkap satu paket beserta profil dan koordinat gerai |
| **POST** | `/api/v1/merchant/stores` | Penjual | Menyimpan atau memperbarui profil serta koordinat lokasi gerai |
| **POST** | `/api/v1/merchant/bundles` | Penjual | Membuat paket makanan berlebih baru setelah foto diunggah |
| **PATCH** | `/api/v1/merchant/bundles/:id` | Penjual | Memperbarui stok tersedia, harga, jam pengambilan, atau status aktif paket |
| **POST** | `/api/v1/orders` | Pembeli | Membuat pesanan baru secara atomik dan mengurangi stok paket |
| **GET** | `/api/v1/orders/me` | Pembeli | Mengambil daftar pesanan aktif maupun riwayat milik pembeli |
| **POST** | `/api/v1/orders/:id/cancel` | Pembeli | Membatalkan pesanan `CONFIRMED` dan mengembalikan stok ke `food_bundles` |
| **GET** | `/api/v1/merchant/orders` | Penjual | Menampilkan pesanan masuk dan selesai untuk gerai milik penjual |
| **POST** | `/api/v1/merchant/orders/verify-qr` | Penjual | Memvalidasi `qr_token` atau `pickup_code` dan menyelesaikan pesanan |

### Contoh Payload Pemesanan: `POST /api/v1/orders`

Permintaan dari klien Flutter:

```json
{
  "bundle_id": "9f1c2e7a-4b3a-4d1f-9a21-6c8e0f112233",
  "quantity": 1,
  "payment_method": "PAY_AT_STORE"
}
```

Respons sukses `201 Created`:

```json
{
  "order_id": "d4a9b112-8871-4c22-910a-5e32f0a1b2c3",
  "status": "CONFIRMED",
  "quantity": 1,
  "total_price": 18000,
  "qr_token": "SLY-8F91D2A4E7B64C09",
  "pickup_code": "A7K4M9",
  "expires_at": "2026-12-17T21:30:00+07:00"
}
```

### Contoh Payload Validasi Penjual: `POST /api/v1/merchant/orders/verify-qr`

Permintaan dari layar pemindai penjual:

```json
{
  "code": "SLY-8F91D2A4E7B64C09"
}
```

Respons sukses `200 OK`:

```json
{
  "order_id": "d4a9b112-8871-4c22-910a-5e32f0a1b2c3",
  "buyer_name": "Budi Santoso",
  "bundle_title": "Paket Roti Sore Isi 4",
  "quantity": 1,
  "total_price": 18000,
  "status": "COMPLETED",
  "verified_at": "2026-12-17T20:42:15+07:00"
}
```

### Kode Status HTTP Wajib

| Kode HTTP | Kondisi Pemicu | Tindak Lanjut di Flutter |
| --- | --- | --- |
| **200 / 201** | Permintaan atau pembuatan data berhasil | Perbarui state UI dan tampilkan konfirmasi sukses |
| **400 Bad Request** | Format data tidak valid atau harga diskon tidak lebih rendah dari harga asli | Tampilkan pesan validasi pada bidang formulir terkait |
| **401 Unauthorized** | Token tidak disertakan atau kedaluwarsa | Arahkan pengguna kembali ke halaman masuk |
| **403 Forbidden** | Pembeli mengakses endpoint penjual atau penjual memindai QR gerai lain | Tampilkan peringatan hak akses ditolak |
| **404 Not Found** | ID paket atau kode QR tidak ditemukan | Tampilkan keterangan kode tidak terdaftar |
| **409 Conflict** | Stok habis saat pemesanan atau kode QR sudah pernah digunakan sebelumnya | Segarkan data katalog atau tampilkan waktu pemindaian sebelumnya |
| **410 Gone** | Pesanan sudah melewati batas waktu pengambilan `expires_at` | Tampilkan status pesanan kedaluwarsa |

---

## 9. Arsitektur Aplikasi Flutter dan Paket Utama

### Struktur Direktori Fitur

```text
lib/
├── core/
│   ├── constants/        # Konfigurasi URL API, tema warna, dan label kategori
│   ├── network/          # Klien HTTP, interceptor JWT, dan pemetaan galat
│   └── utils/            # Format rupiah, kalkulasi jarak Haversine, dan format jam
├── features/
│   ├── auth/             # Login, registrasi, dan manajemen sesi peran
│   ├── buyer_explore/    # Daftar paket, pencarian, filter lokasi, dan rincian paket
│   ├── orders/           # Pemesanan, tiket kode QR, pembatalan, dan riwayat
│   ├── merchant_store/   # Profil gerai, formulir paket, dan unggah foto
│   └── merchant_scan/    # Pemindai kamera QR dan input kode cadangan
└── main.dart
```

### Rekomendasi Paket Flutter

- **Klien API dan Backend:** `dio` untuk REST API mandiri atau `supabase_flutter` jika memanfaatkan backend terkelola sekaligus fitur langganan waktu nyata.
- **Manajemen State:** `flutter_riverpod` atau `provider` untuk menjaga pemisahan antara lapisan UI, repositori data, dan logika bisnis.
- **Lokasi dan Peta:** `geolocator` untuk koordinat GPS perangkat serta `flutter_map` berbasis OpenStreetMap sebagai solusi peta bebas biaya kartu kredit.
- **Kode QR dan Kamera:** `qr_flutter` untuk merender kode QR tiket pembeli, `mobile_scanner` untuk membaca kode dari sisi penjual, dan `image_picker` untuk mengambil foto paket makanan.
- **Penyimpanan Lokal:** `flutter_secure_storage` untuk menyimpan token JWT secara aman di perangkat.

---

## 10. Kasus Tepi dan Aturan Penanganan

- **Perebutan stok terakhir:** Transaksi pemesanan di backend dijalankan memakai penguncian baris basis data atau fungsi RPC atomik. Jika 2 pengguna memesan 1 stok tersisa bersamaan, transaksi pertama sukses dan transaksi kedua menerima status `409 Conflict`.
- **Pemindaian ganda kode QR:** Jika penjual memindai ulang kode QR yang sudah berstatus `COMPLETED`, server menolak dengan status `409` dan mengembalikan keterangan waktu pengambilan awal.
- **Kamera kasir gagal membaca QR:** Layar pemindai menyediakan bidang input manual 6 karakter `pickup_code` sebagai jalur cadangan dengan validasi endpoint yang sama.
- **Izin GPS ditolak pembeli:** Aplikasi tidak langsung mengalami crash, melainkan beralih ke lokasi default pusat kota yang dapat diubah manual oleh pengguna.
- **Pembatalan terlambat:** Jika pembeli menekan tombol batal sesaat setelah penjual memindai kode QR atau sesudah batas waktu pengambilan lewat, server menolak pembatalan dan memaksa klien memuat ulang status terbaru.
- **Makanan habis waktu pengambilan:** Penjual dapat melihat penanda kedaluwarsa otomatis pada pesanan yang tidak diambil melewati `expires_at` tanpa mengganggu stok paket baru di hari berikutnya.

---

## 11. Rencana Pengerjaan Bertahap dan Skenario Demo

### Tahapan Implementasi 4 Minggu

| Minggu | Target Capaian Utama | Luaran Terukur |
| --- | --- | --- |
| **Minggu 1** | Perancangan basis data, autentikasi peran ganda, dan kontrak API | Skema tabel aktif beserta pengujian endpoint registrasi dan masuk |
| **Minggu 2** | Modul Penjual untuk profil gerai, unggah foto, dan CRUD paket makanan | Penjual mampu menayangkan paket makanan lengkap dari perangkat Android |
| **Minggu 3** | Modul Pembeli untuk katalog lokasi, filter, pemesanan atomik, dan tiket QR | Transaksi pemesanan mengurangi stok real-time dan memunculkan kode QR |
| **Minggu 4** | Modul pemindai QR penjual, penanganan kasus tepi, pengujian dua perangkat, dan persiapan presentasi | Skenario uji akhir lulus tanpa galat utama serta dokumentasi proyek siap |

### Skenario Pengujian Saat Demo Praktikum

1. Siapkan 2 perangkat atau 1 perangkat fisik dan 1 emulator yang masuk ke 2 peran berbeda secara bersamaan.
2. Pada perangkat Penjual, buat 1 paket roti berlebih baru dengan stok sebanyak 1 unit.
3. Pada perangkat Pembeli, segarkan katalog, tunjukkan bahwa paket tampil sesuai jarak lokasi, lalu lakukan pemesanan.
4. Perlihatkan bahwa pada perangkat Penjual stok berubah menjadi 0 dan pesanan masuk muncul pada tab aktif, kemudian uji pemesanan ulang untuk membuktikan respons penolakan stok habis.
5. Pindai kode QR dari layar Pembeli menggunakan kamera perangkat Penjual, lalu pindai ulang kode yang sama untuk memperlihatkan validasi penolakan kode sekali pakai.

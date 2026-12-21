# Sistem Desain Visual — SisaLayak (`DESIGN_SYSTEM.md`)

Dokumen ini mengunci identitas visual, token desain, komponen antarmuka, dan aturan tata letak untuk aplikasi Flutter **SisaLayak**. Acuan visual diadaptasi dari gaya antarmuka segar bernuansa *mint/teal* (layar beranda pembeli) dan kartu digital bersih berfokus tinggi (layar tiket pengambilan kode QR).

---

## 1. Prinsip Desain
* **Segar dan Ramah Lingkungan:** Didominasi warna *teal/mint* yang memberi kesan bersih, hemat, dan aman untuk makanan.
* **Keputusan Cepat:** Informasi krusial (harga diskon, sisa stok, dan batas waktu ambil) selalu menonjol secara visual tanpa tertutup dekorasi berlebih.
* **Keterbacaan Tinggi:** Khusus pada layar tiket pengambilan QR, area kode harus memiliki kontras hitam-di-atas-putih murni agar cepat terbaca oleh pemindai kamera di pencahayaan minim.

---

## 2. Palet Warna (Color Tokens)

| Nama Token | Kode Hex | Penggunaan Utama |
| :--- | :--- | :--- |
| `primary` | `#2FB996` | Warna utama merek, tombol aksi utama (CTA), ikon tab aktif, sakelar gerai buka |
| `primaryDark` | `#1E8E72` | Keadaan tombol ditekan (*pressed*), teks sorotan pada banner hijau |
| `primarySoft` | `#E8F8F4` | Latar belakang kartu informasi lokasi, *badge* kategori aktif, dan gradien atas layar QR |
| `accentOrange` | `#F46A25` | Lencana diskon, harga coret/peringatan stok hampir habis, ikon kategori makanan |
| `accentAmber` | `#F6B12D` | Lencana status menunggu, bintang/info pengingat waktu ambil |
| `surface` | `#FFFFFF` | Latar belakang kartu, *bottom navigation bar*, dan kanvas tiket kode QR |
| `background` | `#F8FAF9` | Latar belakang utama seluruh layar (*scaffold background*) |
| `textPrimary` | `#1A2421` | Judul layar, nama paket, harga diskon, dan tombol sekunder gelap (seperti tombol Hubungi Gerai) |
| `textSecondary` | `#647470` | Nama gerai, jarak lokasi, subjudul, deskripsi, dan tab navigasi tidak aktif |
| `border` | `#E2EBE8` | Garis pemisah tipis (*divider*) dan tepi kartu/kolom input |
| `statusSuccess` | `#22A06B` | Status pesanan `COMPLETED` dan pesan validasi QR berhasil |
| `statusDanger` | `#E5484D` | Status `CANCELLED` / `EXPIRED`, stok habis, dan pesan galat |

---

## 3. Tipografi (Typography)
Gunakan **Plus Jakarta Sans** atau **Inter** (melalui paket `google_fonts` atau font lokal) untuk keterbacaan angka dan harga yang tajam.

| Gaya Teks | Ukuran / Bobot | Penggunaan |
| :--- | :--- | :--- |
| `displayLarge` | `24sp` / Bold | Judul utama halaman atau total pendapatan gerai |
| `titleLarge` | `18sp` / Bold | Judul bagian (mis. "Kategori", "Paket Terdekat") dan judul tiket QR |
| `titleMedium` | `16sp` / SemiBold | Nama paket makanan pada kartu dan nama gerai |
| `bodyMedium` | `14sp` / Regular | Deskripsi paket, alamat gerai, dan isi syarat ketentuan |
| `labelLarge` | `14sp` / SemiBold | Teks tombol utama, tab aktif, dan kode pengambilan 6 karakter |
| `labelSmall` | `11sp` / Medium | Label navigasi bawah, lencana stok, dan keterangan waktu |

---

## 4. Spasi, Radius, dan Elevasi

* **Kelipatan Spasi (Grid):** Gunakan basis `4px` (`8`, `12`, `16`, `20`, `24`). Margin horizontal standar halaman adalah `16dp`.
* **Corner Radius:**
  * Kartu paket & kartu informasi: `16dp`
  * Tombol utama & kolom input: `12dp`
  * Lencana/Chip kategori & stok: `8dp` (atau `999dp` untuk bentuk kapsul)
  * Kartu tiket QR: `24dp`
* **Elevasi & Bayangan:** Hindari bayangan tebal. Gunakan tepi tipis `1px` warna `#E2EBE8` atau bayangan sangat halus (`opacity: 0.05`, `blurRadius: 12`, `offset: (0, 4)`).

---

## 5. Spesifikasi Layar Kunci (Berdasarkan Referensi)

### 5.1 Beranda Pembeli (`Jelajah`)
Mengadaptasi struktur bersih referensi pertama yang disederhanakan untuk fokus MVP:
1. **Header Lokasi & Banner:** Kartu sapaan berwarna `primary` (`#2FB996`) yang menampilkan lokasi GPS aktif dan tombol ubah radius, disertai banner ringkas ajakan selamatkan makanan hari ini.
2. **Ringkasan Singkat (Dua Kolom):** Kartu putih terbagi garis vertikal tipis untuk menampilkan total **Paket Diselamatkan** dan **Total Penghematan (Rp)**.
3. **Kisi Kategori (4 Ikon):** Satu baris berisi 4 kategori utama SisaLayak (*Roti & Kue*, *Nasi & Lauk*, *Minuman*, *Jajanan Pasar*) dengan ilustrasi ikon berwarna dan label di bawahnya.
4. **Daftar Paket Terdekat:** Kartu horizontal/vertikal menampilkan foto `1:1` atau `16:9`, lencana sisa stok (`accentOrange`), harga asli dicoret, harga diskon tegas (`textPrimary` / `primaryDark`), jarak (`km`), dan jam ambil.
5. **Bottom Navigation Bar (3 Tab):** `Jelajah`, `Pesanan`, dan `Profil` (tanpa tab Forum).

Untuk pratinjau UI, halaman Jelajah menampilkan pencarian lokal, filter kategori, dan kartu paket berisi harga, stok, jarak, serta jam ambil. Setiap paket contoh diberi penanda bahwa datanya bukan dari katalog aktif. Daftar vertikal dipakai agar informasi utama tetap mudah dipindai pada lebar layar ponsel.

### 5.2 Tiket Pengambilan Kode QR
Mengadaptasi langsung referensi kedua dengan fokus kontras pemindaian:
1. **Latar Belakang Atas:** Gradien lembut dari `primarySoft` (`#E8F8F4`) menuju `surface` (`#FFFFFF`).
2. **Header Kartu:** Judul singkat (*"Tiket Pengambilan"*), nama gerai, dan instruksi menunjukkan layar ke kasir.
3. **Rincian Kunci (Rata Kiri–Kanan):** Baris ringkas untuk **Batas Ambil**, **Jumlah Paket**, dan **Total Bayar di Toko**.
4. **Blok Kode QR (Fokus Utama):** Kode QR berukuran minimal `200x200 dp` di tengah dengan bingkai putih murni tanpa motif/gradien di belakangnya.
5. **Kode Cadangan Alfanumerik:** Kolom abu-abu sangat lembut berisi label *"Kode Pengambilan"* di kiri dan `pickup_code` 6 karakter tebal (*monospace/letter-spacing*) di kanan.
6. **Dua Tombol Aksi Sejajar:**
   * Kiri (Gelap `#1A2421`): **Hubungi Gerai** dengan ikon telepon/pesan.
   * Kanan (Lembut `#E8F8F4` teks `#1E8E72`): **Lihat di Peta** dengan ikon lokasi.
7. **Syarat & Ketentuan Singkat:** Daftar poin kecil di bagian bawah (mis. pembayaran di tempat, batas waktu ambil).

---

## 6. Empat Kondisi Layar Wajib
Setiap layar yang memuat data dari web service **wajib** mengimplementasikan:
1. **Loading:** *Shimmer skeleton* atau `CircularProgressIndicator` berwarna `primary`.
2. **Empty:** Ikon sederhana dengan teks ramah (mis. *"Belum ada paket di sekitar Anda"*) dan tombol segarkan atau perluas radius.
3. **Error:** Pesan galat jelas dari server beserta tombol **Coba Lagi**.
4. **Data:** Tampilan konten normal sesuai spesifikasi di atas.

## 7. Layar Autentikasi

- Halaman masuk menggunakan satu kolom yang bisa digulir agar formulir tetap dapat dijangkau saat keyboard perangkat terbuka.
- Logo yang sudah tersedia menjadi pengenal produk; form meminta email dan kata sandi untuk masuk sebagai pembeli atau penjual.
- Tombol utama memakai `#176B56` dengan teks putih karena pasangan tersebut memiliki rasio kontras 6.41:1, sedangkan teks putih pada warna merek `#2FB996` hanya 2.47:1.
- Form login hanya memvalidasi format input lalu membuka pratinjau dashboard; teks di bawah form menegaskan bahwa akun belum diperiksa.

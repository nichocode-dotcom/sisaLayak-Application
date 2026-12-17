# Kontrak REST API — SisaLayak (v1)

Dokumen ini menjadi kesepakatan tunggal antara backend web service dan aplikasi Flutter **SisaLayak**.

- **Base URL:** `/api/v1` (atau endpoint RPC/REST Supabase setara)
- **Format Data:** `application/json`
- **Autentikasi:** Header `Authorization: Bearer <jwt_token>` wajib untuk seluruh endpoint kecuali `/auth/register` dan `/auth/login`.

---

## 1. Format Respons Galat Seragam

Setiap kegagalan API mengembalikan kode status HTTP sesuai konteks dengan struktur JSON berikut:

```json
{
  "error": {
    "code": "CONFLICT",
    "message": "Stok paket tidak mencukupi"
  }
}
```

| Kode HTTP | Nilai `error.code` | Penjelasan |
| :--- | :--- | :--- |
| `400` | `BAD_REQUEST` | Input tidak valid (mis. harga diskon >= harga asli) |
| `401` | `UNAUTHORIZED` | Token JWT tidak ada atau kedaluwarsa |
| `403` | `FORBIDDEN` | Hak akses peran tidak sesuai atau bukan pemilik data |
| `404` | `NOT_FOUND` | Sumber daya atau kode QR tidak ditemukan |
| `409` | `CONFLICT` | Stok habis saat pemesanan atau kode QR sudah dipakai |
| `410` | `GONE` | Batas waktu pengambilan paket sudah berakhir |

---

## 2. Daftar Endpoint

### 2.1 Autentikasi & Profil

#### `POST /auth/register` (Publik)
Request:
```json
{
  "full_name": "Budi Santoso",
  "email": "budi@example.com",
  "password": "Password123!",
  "phone": "081234567890",
  "role": "buyer"
}
```
Response `201 Created`:
```json
{
  "user": {
    "id": "u1a2b3c4-0000-0000-0000-000000000001",
    "full_name": "Budi Santoso",
    "role": "buyer"
  },
  "access_token": "eyJhbGciOi..."
}
```

#### `POST /auth/login` (Publik)
Request:
```json
{
  "email": "budi@example.com",
  "password": "Password123!"
}
```
Response `200 OK`: sama seperti `/auth/register`.

#### `GET /me` (Terautentikasi)
Response `200 OK`: mengembalikan profil pengguna aktif beserta objek `store` jika `role == "merchant"`.

---

### 2.2 Katalog Pembeli

#### `GET /bundles` (Pembeli)
Query Params:
- `lat` (double, opsional): lintang pengguna
- `lng` (double, opsional): bujur pengguna
- `radius` (double, opsional, default `5`): radius dalam kilometer
- `category` (string, opsional): `roti_kue` | `nasi_lauk` | `minuman` | `jajanan_pasar`
- `search` (string, opsional): kata kunci nama paket atau gerai

Response `200 OK`:
```json
{
  "data": [
    {
      "id": "9f1c2e7a-4b3a-4d1f-9a21-6c8e0f112233",
      "title": "Paket Roti Sore Isi 4",
      "category": "roti_kue",
      "image_url": "https://storage.example.com/bundles/roti-sore.jpg",
      "original_price": 40000,
      "discounted_price": 18000,
      "stock_available": 3,
      "pickup_start_at": "2026-12-17T19:00:00+07:00",
      "pickup_end_at": "2026-12-17T21:30:00+07:00",
      "distance_km": 1.2,
      "store": {
        "id": "s1111111-1111-1111-1111-111111111111",
        "store_name": "Toko Roti Hangat",
        "address": "Jl. Kaliurang Km 5, Yogyakarta",
        "latitude": -7.7621,
        "longitude": 110.3792
      }
    }
  ]
}
```

#### `GET /bundles/:id` (Pembeli)
Response `200 OK`: objek lengkap satu paket beserta `description`, `stock_total`, dan informasi gerai.

---

### 2.3 Transaksi Pembeli

#### `POST /orders` (Pembeli)
Memanggil transaksi atomik (`create_order_atomic`).

Request:
```json
{
  "bundle_id": "9f1c2e7a-4b3a-4d1f-9a21-6c8e0f112233",
  "quantity": 1,
  "payment_method": "PAY_AT_STORE"
}
```

Response `201 Created`:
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

#### `GET /orders/me` (Pembeli)
Query Params:
- `status` (opsional): `active` (`CONFIRMED`) | `history` (`COMPLETED`, `CANCELLED`, `EXPIRED`)

Response `200 OK`: daftar pesanan milik pembeli.

#### `POST /orders/:id/cancel` (Pembeli)
Memanggil transaksi atomik (`cancel_order_atomic`).

Response `200 OK`:
```json
{
  "order_id": "d4a9b112-8871-4c22-910a-5e32f0a1b2c3",
  "status": "CANCELLED"
}
```

---

### 2.4 Gerai & Validasi Penjual

#### `POST /merchant/stores` (Penjual)
Request:
```json
{
  "store_name": "Toko Roti Hangat",
  "address": "Jl. Kaliurang Km 5, Yogyakarta",
  "latitude": -7.7621,
  "longitude": 110.3792,
  "close_time": "22:00",
  "is_open": true
}
```
Response `200 OK`: objek gerai yang tersimpan.

#### `POST /merchant/bundles` (Penjual)
Request:
```json
{
  "title": "Paket Roti Sore Isi 4",
  "category": "roti_kue",
  "description": "Campuran roti manis dan tawar layak konsumsi.",
  "image_url": "https://storage.example.com/bundles/roti-sore.jpg",
  "original_price": 40000,
  "discounted_price": 18000,
  "stock_total": 5,
  "pickup_start_at": "2026-12-17T19:00:00+07:00",
  "pickup_end_at": "2026-12-17T21:30:00+07:00"
}
```
Response `201 Created`: objek paket baru dengan `stock_available == stock_total`.

#### `PATCH /merchant/bundles/:id` (Penjual)
Request: satu atau lebih kolom yang ingin diperbarui (mis. `stock_available`, `is_active`, atau `discounted_price`).
Response `200 OK`: objek paket terbaru.

#### `GET /merchant/orders` (Penjual)
Query Params: `status` (opsional: `CONFIRMED` | `COMPLETED` | `CANCELLED` | `EXPIRED`).
Response `200 OK`: daftar pesanan masuk pada gerai milik penjual.

#### `POST /merchant/orders/verify-qr` (Penjual)
Memanggil transaksi atomik (`verify_order_qr`). Menerima `qr_token` maupun `pickup_code` 6 karakter.

Request:
```json
{
  "code": "SLY-8F91D2A4E7B64C09"
}
```

Response `200 OK`:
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
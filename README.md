# 🌿 Herbalife Nutrition App

**Aplikasi E-Commerce Produk Nutrisi Herbalife Berbasis Android Menggunakan Flutter, RESTful API, dan Supabase.**

## 📖 Deskripsi

Herbalife Nutrition App merupakan aplikasi mobile berbasis Android yang dirancang untuk memudahkan pengguna dalam melihat, mencari, dan membeli berbagai produk nutrisi Herbalife.

Aplikasi ini dikembangkan menggunakan Flutter sebagai framework frontend, RESTful API sebagai penghubung data aplikasi dengan backend, serta Supabase untuk mendukung autentikasi pengguna.

Proyek ini dikembangkan sebagai bagian dari pengembangan aplikasi di bidang Teknik Informatika.

## 🎯 Tujuan

- Mempermudah pengguna dalam mencari informasi produk Herbalife.
- Menyediakan katalog produk nutrisi secara digital.
- Mempermudah proses pemesanan produk.
- Mengimplementasikan integrasi aplikasi Flutter dengan RESTful API.
- Menerapkan autentikasi pengguna menggunakan Supabase.

## ✨ Fitur Aplikasi

### Pengguna

- Login dan registrasi akun.
- Login menggunakan Google.
- Melihat katalog produk.
- Mencari produk.
- Melihat produk berdasarkan kategori.
- Melihat detail produk.
- Menambahkan produk ke keranjang.
- Melakukan checkout.
- Melihat dan mengelola profil pengguna.

### Administrator

- Login administrator.
- Mengelola data produk.
- Menambahkan produk.
- Mengubah informasi produk.
- Menghapus produk.
- Melihat data pesanan.
- Memperbarui status pesanan.

## 🛠️ Teknologi yang Digunakan

| Teknologi    | Kegunaan                               |
| ------------ | -------------------------------------- |
| Flutter      | Pengembangan aplikasi mobile           |
| Dart         | Bahasa pemrograman frontend            |
| Elysia.js    | Framework backend REST API             |
| TypeScript   | Bahasa pemrograman backend             |
| Bun          | JavaScript runtime dan package manager |
| Supabase     | Autentikasi dan layanan database       |
| Git & GitHub | Version control dan penyimpanan kode   |

## 📂 Struktur Proyek

```text
herbalife_nutrition/
│
├── android/
├── assets/
├── lib/
│   ├── models/
│   │   └── product_model.dart
│   │
│   ├── screens/
│   │   ├── auth_page.dart
│   │   ├── admin_products_page.dart
│   │   └── admin_orders_page.dart
│   │
│   ├── services/
│   │   ├── api_service.dart
│   │   └── auth_service.dart
│   │
│   ├── main.dart
│   └── supabase_config.dart
│
├── pubspec.yaml
├── analysis_options.yaml
└── README.md
```

## ⚙️ Persyaratan

Sebelum menjalankan aplikasi, pastikan perangkat sudah memiliki:

- Flutter SDK
- Dart SDK
- Android Studio
- Visual Studio Code
- Bun Runtime
- Git

## 🚀 Instalasi dan Menjalankan Aplikasi

### 1. Clone Repository

```bash
git clone https://github.com/hanannafi/herbalife-nutrition-app.git
```

### 2. Masuk ke Folder Project

```bash
cd herbalife-nutrition-app
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Konfigurasi Supabase

Sesuaikan konfigurasi Supabase pada file:

```text
lib/supabase_config.dart
```

Isi URL dan anon/publishable key dari proyek Supabase milik sendiri.

### 5. Jalankan Backend REST API

Masuk ke folder backend Elysia, kemudian jalankan:

```bash
bun install
bun run index.ts
```

Backend berjalan pada:

```text
http://127.0.0.1:3001
```

### 6. Jalankan Aplikasi Flutter

Hubungkan perangkat Android atau jalankan emulator, lalu gunakan:

```bash
flutter run
```

**Catatan:** Pastikan alamat API pada aplikasi sesuai dengan lingkungan perangkat yang digunakan. Untuk koneksi Android melalui USB, konfigurasi ADB reverse dapat digunakan jika diperlukan.

## 🔗 Repository

**GitHub:** [https://github.com/hanannafi/herbalife-nutrition-app](https://github.com/hanannafi/herbalife-nutrition-app)

## 👨‍💻 Developer

**Muhammad Hanan Annafi**

Mahasiswa Teknik Informatika

GitHub: [@hanannafi](https://github.com/hanannafi)

---

\<p align="center">   \<b>Herbalife Nutrition App\</b>\<br>   Digital Solution for Nutrition Product Shopping. \</p>

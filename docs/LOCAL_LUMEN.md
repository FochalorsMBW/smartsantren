# SmartSantren Local Development

SmartSantren memakai Lumen 11.2, PHP 8.2, dan MariaDB 10.4 dari XAMPP.
Backend final berada di folder `backend` dan berjalan pada port `8000`.

Selama fase paralel belum dipotong-alih, Lumen berada di `backend_lumen` dan
berjalan pada port `8001`. Script di folder `scripts` mendeteksi kedua keadaan
tersebut secara otomatis.

Setelah semua server backend dihentikan, cutover final dapat dijalankan dengan:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\finalize_lumen_cutover.ps1
```

Script memvalidasi path, menolak cutover saat port backend masih aktif, dan
mengembalikan Laravel ke posisi awal jika pemindahan Lumen gagal.

## Prasyarat

- XAMPP dengan PHP 8.2 dan MariaDB 10.4.
- Composer 2.
- Flutter SDK.
- Node.js untuk menyajikan hasil build web.

Pastikan ekstensi PHP `pdo_mysql` dan `mysqli` aktif.

## Database

Nyalakan MySQL dari XAMPP Control Panel, lalu buat database:

```sql
CREATE DATABASE smartsantren_lumen
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

CREATE DATABASE smartsantren_lumen_test
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
```

Salin `backend/.env.example` menjadi `backend/.env`. Konfigurasi lokal default:

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=smartsantren_lumen
DB_USERNAME=root
DB_PASSWORD=
```

## Instalasi Backend

```powershell
cd backend
composer install
C:\xampp\php\php.exe artisan migrate:fresh --seed
```

Seeder hanya membuat identitas pondok dan permission default. Seeder tidak
membuat admin, mentor, santri, approval, atau catatan demo.

Buat admin pertama:

```powershell
C:\xampp\php\php.exe artisan smartsantren:create-admin
```

Jalankan API:

```powershell
C:\xampp\php\php.exe -S 127.0.0.1:8000 -t public
```

Health check:

```text
http://127.0.0.1:8000/up
```

## Menjalankan Flutter

Mode debug otomatis memakai `http://127.0.0.1:8000/api/v1`.

```powershell
flutter run -d chrome
```

Untuk menetapkan URL secara eksplisit:

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

## Pengujian

Backend:

```powershell
cd backend
C:\xampp\php\php.exe vendor\bin\phpunit --testdox
```

Flutter:

```powershell
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
```

Backend test selalu memakai `smartsantren_lumen_test`, bukan database lokal
utama dan bukan SQLite.

## Reset Database Lokal

Perintah berikut menghapus seluruh data operasional lokal, membuat ulang
schema, lalu memasukkan setting default:

```powershell
cd backend
C:\xampp\php\php.exe artisan migrate:fresh --seed
C:\xampp\php\php.exe artisan smartsantren:create-admin
```

## Struktur Arsip

- `backend`: Lumen aktif.
- `backend_laravel_archive`: Laravel lama untuk referensi kontrak.
- `docs/archive/online-deployment`: konfigurasi Railway/Firebase lama yang
  tidak lagi dijalankan.

Jangan menjalankan backend aktif dan arsip pada database yang sama.

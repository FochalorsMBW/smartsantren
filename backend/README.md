# SmartSantren Backend

Backend lokal SmartSantren memakai Lumen 11.2, PHP 8.2, dan MariaDB/XAMPP.

Panduan setup lengkap ada di `../docs/LOCAL_LUMEN.md`.

## Perintah Utama

```powershell
composer install
C:\xampp\php\php.exe artisan migrate:fresh --seed
C:\xampp\php\php.exe artisan smartsantren:create-admin
C:\xampp\php\php.exe -S 127.0.0.1:8000 -t public
```

## Catatan

- Backend ini dipakai sebagai sumber data operasional lokal.
- Data demo operasional tidak disiapkan di seed.
- Admin dibuat manual lewat command artisan.

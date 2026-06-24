# SmartSantren

SmartSantren adalah aplikasi manajemen pesantren berbasis Flutter dengan backend lokal Lumen untuk pengelolaan admin dan mentor. Role santri tetap menjadi data arsip/future module sesuai kebijakan zero gadget.

## Isi Repo

- `lib/` - aplikasi Flutter
- `backend/` - API lokal Lumen
- `docs/LOCAL_LUMEN.md` - panduan setup lokal
- `scripts/` - skrip bantu setup dan reset lokal

## Jalankan Lokal

1. Nyalakan MariaDB/XAMPP.
2. Jalankan backend sesuai panduan di `docs/LOCAL_LUMEN.md`.
3. Jalankan Flutter web dengan API lokal:

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

## Build

```powershell
flutter build web --release --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

## Catatan

- Repo ini dibuat untuk lingkungan lokal dan portofolio.
- Data produksi tidak dipaketkan di repo.
- Akses santri langsung tetap diarsipkan.

# SmartSantren V1 Demo Dry Run Result

Tanggal: 12 Juni 2026

Target: validasi kesiapan demo berdasarkan checklist 1 halaman.

## Status

Layak lanjut ke demo manual/presentasi.

## Validasi yang Dieksekusi

### Server Lokal

URL: `http://localhost:8091/`

Hasil:

- Status HTTP: `200`
- Title: `SmartSantren`
- Flutter bootstrap: tersedia

### Auth dan Zero Gadget

Perintah:

```powershell
C:\tools\flutter\bin\flutter.bat test --no-pub --reporter expanded test\auth_routing_test.dart
```

Hasil:

- Admin login masuk dashboard admin.
- Mentor login masuk dashboard mentor.
- Santri login diarahkan ke halaman arsip zero gadget.
- Quick login santri tidak ditampilkan sebagai jalur publik.

### Approval Queue dan E2E Admin-Mentor

Perintah:

```powershell
C:\tools\flutter\bin\flutter.bat test --no-pub --reporter expanded test\approval_queue_test.dart test\admin_mentor_e2e_v1_test.dart
```

Hasil:

- Mentor registration request menunggu approval admin.
- Transfer mentor menunggu approval admin.
- Admin overview menampilkan preview antrean approval.
- Setelah approval, santri masuk ke mentor tujuan.
- Mentor dapat input setoran, tilawah, dan sholat wajib.
- Admin dapat membaca data yang diinput mentor.
- PDF admin dan mentor berhasil dibangun dalam E2E test.
- Data tetap persist setelah repository reload.

### UI Consistency, Profile, dan Preferences

Perintah:

```powershell
C:\tools\flutter\bin\flutter.bat test --no-pub --reporter expanded test\ui_consistency_test.dart test\profile_preferences_ia_test.dart
```

Hasil:

- Controlled liquid glass token tetap valid.
- Profile hanya berisi identitas dan aksi akun.
- Preferensi Aplikasi memakai state yang benar.
- Notification panel dan Riwayat Aktivitas valid.
- Admin overview memakai insight operasional.
- Toolbar direktori admin konsisten.
- Mentor detail, dialog, laporan, dan form pendaftaran valid.
- FAQ mentor tidak memakai copy lama seperti data sensitif yang tidak dipakai V1.

## Catatan Keterbatasan

Browser automation in-app tidak bisa dikontrol dari sesi ini karena runtime script Browser plugin tidak tersedia di cache lokal. Validasi visual interaktif penuh tetap perlu dilakukan manual di browser yang sudah terbuka.

Yang sudah dipastikan dari sisi non-visual:

- app ter-serve dengan benar
- route dan role berjalan
- approval queue berjalan
- E2E admin-mentor berjalan
- UI widget utama lolos test
- dokumen demo siap dipakai

## Rekomendasi Saat Membuka Browser Manual

Ikuti:

`analysis_reports/demo_checklist_1_page_v1.md`

Fokus cek manual:

1. Tidak ada overflow pada viewport mobile.
2. Bottom navigation tidak menutup tombol penting.
3. Modal approval dan form mentor terlihat konsisten di dark/light mode.
4. Detail santri fokus pada Hafalan, Tilawah, dan Sholat.
5. Laporan PDF dicoba di browser normal jika ingin memastikan download.

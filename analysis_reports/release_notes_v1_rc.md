# SmartSantren V1 Release Candidate Notes

Tanggal: 12 Juni 2026

Status: Release Candidate untuk demo pembimbing.

## Ringkasan

SmartSantren V1 diposisikan sebagai sistem operasional Admin dan Mentor. Santri tetap menjadi data utama, tetapi akses langsung santri diarsipkan mengikuti kebijakan zero gadget.

Fokus release candidate:

- Admin mengelola santri, mentor, approval, assignment, sistem, laporan, dan riwayat aktivitas.
- Mentor mengelola santri binaan, setoran hafalan, tilawah, sholat wajib, pengajuan pendaftaran, transfer mentor, dan laporan bimbingan.
- Aplikasi menghindari fitur yang terlihat aktif tetapi belum benar-benar tersedia.
- UI memakai pendekatan controlled liquid glass agar tetap khas tetapi terbaca di dark dan light mode.

## Fitur Utama

### Admin

- Dashboard Admin berisi insight operasional:
  - `Belum Dibina`
  - `Antrean Persetujuan`
  - `Catatan Perlu Dicek`
  - `Beban Mentor`
- Direktori Santri:
  - search
  - filter
  - sort
  - grid scan cepat
  - paged directory architecture
- Rekap Ibadah:
  - monitoring keterisian catatan
  - filter periode
  - follow-up list
  - copy netral, bukan penilaian spiritual
- Direktori Mentor:
  - ID mentor
  - status
  - jumlah binaan
  - edit/hapus mentor
- Binaan:
  - grouping mentor
  - santri belum dibina
  - transfer mentor
- Monitoring:
  - distribusi binaan
  - mentor kosong
  - kebutuhan penyeimbangan
  - tanpa ranking/perbandingan personal
- Sistem:
  - `Identitas Pondok`
  - `Hierarki & Akses`
  - reset password mentor lokal
  - log aktivitas lokal
- Laporan Admin PDF:
  - memakai identitas pondok
  - memakai logo SmartSantren
  - memakai terminology V1

### Mentor

- Dashboard Mentor:
  - overview bimbingan
  - aksi cepat
  - laporan bimbingan
- Bimbingan:
  - kartu santri dengan affordance detail
  - input setoran
  - pengajuan transfer mentor
- Detail Santri:
  - fokus pada Hafalan, Tilawah, dan Sholat
  - biodata dibuka dari ikon app bar
  - hero progress hanya menampilkan hafalan aktif/terbaru
  - riwayat hafalan lewat halaman terpisah
- Ajukan Santri Baru:
  - form data inti selaras dengan admin
  - wilayah Sumatera Barat
  - target hafalan picker
  - tahun masuk tidak boleh melebihi tahun berjalan
  - masuk approval queue, tidak langsung aktif
- Sholat:
  - default mencatat sholat wajib
  - status eksplisit `Dicatat` / `Belum dicatat`
- Laporan Bimbingan:
  - monitoring, bukan performa
  - PDF lokal
- FAQ:
  - selaras dengan scope V1
  - tidak menyebut data sensitif yang tidak dipakai V1

### Zero Gadget Santri

- Quick login santri disembunyikan.
- Login role santri diarahkan ke halaman `Akses Santri Diarsipkan`.
- Dashboard santri tetap ada sebagai modul future/arsip, bukan jalur aktif V1.

### Notifikasi Aktivitas

- `Notifikasi Push` diganti menjadi `Notifikasi Aktivitas`.
- Riwayat aktivitas lokal:
  - search
  - filter jenis
  - filter belum dibaca
  - grouping waktu
- Badge mengikuti preferensi notifikasi.
- Tidak menjanjikan OS push notification.

## Fitur yang Diarsipkan atau Future

| Fitur | Status | Catatan |
|---|---|---|
| Dashboard Santri | Diarsipkan | Kebijakan zero gadget |
| Register publik santri | Diarsipkan | Akun santri dikelola admin/mentor |
| Push notification OS | Future | V1 memakai riwayat aktivitas lokal |
| Backend cloud production | Future | V1 memakai repository lokal persisten |
| Login biometrik | Segera hadir | Disabled agar tidak menyesatkan |
| Keuangan | Future/disembunyikan | Tidak masuk scope V1 |
| Pengumuman | Future | Permission ada, modul belum aktif |

## Validasi Terakhir

Validasi yang sudah lulus sebelum release candidate:

- `flutter analyze --no-pub`: no issues
- `flutter test --no-pub --reporter expanded`: 94 tests passed
- `flutter build web --no-pub --no-web-resources-cdn`: sukses
- `http://localhost:8091/`: HTTP 200, title `SmartSantren`, Flutter bootstrap tersedia

Dry-run terarah juga memvalidasi:

- auth admin/mentor/santri archived
- approval queue pendaftaran
- approval queue transfer mentor
- E2E admin-mentor
- input setoran, tilawah, sholat wajib
- PDF admin dan mentor
- profile dan preferensi
- notification center
- UI consistency tokens

## Known Limitations

- Belum backend cloud production.
- Belum OS push notification.
- Browser automation in-app tidak tersedia pada sesi terakhir karena runtime script Browser plugin tidak ada di cache lokal.
- PDF download perlu dicek di browser normal bila ingin memastikan file benar-benar terunduh.
- Warning WASM dari dependency `image-4.5.4` masih muncul saat build web, tetapi build tetap sukses dan warning bukan berasal dari kode aplikasi.
- Data demo memakai local persistence, sehingga angka dashboard bisa berbeda setelah QA.

## Dokumen Demo

- `analysis_reports/demo_pack_v1.md`
- `analysis_reports/demo_checklist_1_page_v1.md`
- `analysis_reports/demo_seed_notes_v1.md`
- `analysis_reports/demo_dry_run_result_v1.md`

## Rekomendasi Commit

Karena worktree berisi perubahan besar lintas fitur, commit RC sebaiknya dilakukan setelah staging dipilah atau setelah dipastikan semua perubahan di status git memang bagian dari V1.

Saran commit message:

```text
chore: prepare SmartSantren V1 release candidate
```

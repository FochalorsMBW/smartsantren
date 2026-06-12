# SmartSantren V1 Demo Pack

Tanggal: 12 Juni 2026

Target demo: SmartSantren V1 sebagai sistem operasional Admin dan Mentor. Akses langsung Santri diarsipkan mengikuti kebijakan zero gadget.

## Ringkasan Posisi V1

SmartSantren V1 bukan aplikasi yang dipakai langsung oleh santri. Santri tetap menjadi data utama, tetapi input dan monitoring dilakukan oleh Admin dan Mentor.

Fokus V1:

- Admin mengelola data santri, mentor, assignment, approval, sistem, dan laporan.
- Mentor mengelola santri binaan, setoran hafalan, tilawah, sholat wajib, dan laporan bimbingan.
- Santri direct access diarahkan ke halaman arsip, bukan dashboard aktif.
- Notifikasi adalah riwayat aktivitas lokal, bukan push notification OS.
- Data memakai repository lokal persisten, belum backend cloud production.

## Akun Demo

| Role | Email | Password | Tujuan Demo |
|---|---|---|---|
| Admin | `admin@smartsantren.id` | `password123` | Dashboard pusat, approval queue, direktori, sistem, laporan |
| Mentor | `mentor@smartsantren.id` | `password123` | Dashboard mentor, bimbingan, detail santri, input catatan, laporan |
| Santri | `santri@smartsantren.id` | `password123` | Membuktikan akses santri diarsipkan |

Catatan: jika data demo pernah dimutasi saat QA, angka header bisa berbeda dari seed awal. Itu normal karena V1 memakai persistence lokal.

## Demo Script 5 Menit

### 1. Buka Konteks Admin

1. Login sebagai Admin.
2. Tunjukkan header Admin Pusat.
3. Jelaskan badge:
   - jumlah santri
   - jumlah mentor
   - status sistem, misalnya `Sistem Aktif`
4. Masuk ke area Dashboard.
5. Tekankan bahwa kartu dashboard bawah bukan duplikasi angka header, tetapi insight operasional:
   - `Belum Dibina`
   - `Antrean Persetujuan`
   - `Catatan Perlu Dicek`
   - `Beban Mentor`

Kalimat demo:

> Bagian atas hanya konteks ringkas. Dashboard bawah dipakai untuk pekerjaan operasional admin, seperti santri belum dibina, antrean persetujuan, dan catatan yang perlu dicek.

### 2. Tunjukkan Approval Queue

1. Klik `Antrean Persetujuan` atau `Lihat semua` pada Pengajuan Terbaru.
2. Tunjukkan filter:
   - Semua
   - Menunggu
   - Pendaftaran
   - Transfer
   - Disetujui
   - Ditolak
3. Buka salah satu pengajuan bila tersedia.
4. Jelaskan dua tipe antrean:
   - Pendaftaran santri baru dari mentor.
   - Transfer mentor untuk santri yang sudah ada.

Kalimat demo:

> Mentor boleh mengajukan santri baru, tetapi santri belum aktif sampai admin menyetujui. Transfer santri antar mentor juga masuk antrean agar pemindahan tetap tercatat dan tidak sepihak.

Jika antrean kosong, jelaskan:

> Dalam kondisi kosong, halaman ini tetap menjadi pusat approval. Pengajuan baru akan muncul setelah mentor mengirim pendaftaran atau transfer.

### 3. Tunjukkan Direktori Santri

1. Buka tab Santri.
2. Tunjukkan Direktori.
3. Gunakan search: nama, ID, mentor, atau target.
4. Tunjukkan sort `Urut: A-Z` dan filter.
5. Jelaskan grid santri.

Kalimat demo:

> Santri memakai grid karena datanya banyak dan admin perlu scanning cepat. Detail data tetap dibuka saat diperlukan.

### 4. Tunjukkan Rekap Ibadah

1. Buka `Rekap Ibadah`.
2. Tunjukkan filter periode:
   - Hari Ini
   - 7 Hari
   - 30 Hari
   - Bulan Ini
3. Tekankan bahwa ini bukan penilaian spiritual.

Kalimat demo:

> Rekap Ibadah membaca keterisian catatan sholat dan tilawah. Ini bukan skor ibadah santri, tetapi alat monitoring agar mentor tahu siapa yang perlu ditindaklanjuti.

### 5. Tunjukkan Direktori Mentor dan Binaan

1. Buka tab Mentor.
2. Tunjukkan Direktori Mentor.
3. Jelaskan layout list mentor:
   - avatar
   - ID mentor
   - status
   - jumlah binaan
4. Buka Binaan.
5. Tunjukkan grouping mentor dan santri binaan.
6. Buka Monitoring.
7. Jelaskan istilah `Monitoring`, bukan `Performa`.

Kalimat demo:

> Mentor tidak diranking. Monitoring dipakai untuk melihat distribusi binaan, mentor kosong, dan mentor yang perlu penyeimbangan beban.

### 6. Tunjukkan Sistem

1. Buka Sistem.
2. Tunjukkan `Identitas Pondok`.
3. Jelaskan bahwa data ini dipakai untuk laporan PDF.
4. Tunjukkan `Hierarki & Akses`.
5. Tekankan zero gadget santri.

Kalimat demo:

> Identitas Pondok dipakai untuk laporan resmi. Untuk akses, santri tidak memakai aplikasi langsung pada V1. Data santri dikelola oleh admin dan mentor.

### 7. Demo Mentor

1. Login sebagai Mentor.
2. Buka Overview Mentor.
3. Tunjukkan ringkasan bimbingan.
4. Buka Bimbingan.
5. Pilih salah satu santri.
6. Di Detail Santri, tunjukkan fokus halaman:
   - Hafalan
   - Tilawah
   - Sholat
7. Buka ikon biodata di kanan atas jika perlu melihat data personal.
8. Input setoran atau catatan bila ingin demo interaktif.

Kalimat demo:

> Detail Santri dibuat fokus untuk aktivitas pembinaan. Biodata tetap ada, tetapi tidak mengganggu ruang utama hafalan, tilawah, dan sholat.

### 8. Demo Laporan

1. Di Admin, buka `Laporan & Ekspor`.
2. Tunjukkan ekspor laporan admin.
3. Di Mentor, buka `Laporan Bimbingan`.
4. Tunjukkan `Minggu ini` dan `Catatan`.

Kalimat demo:

> Laporan V1 masih lokal/PDF, tetapi sudah memakai identitas pondok dan data operasional yang dikelola aplikasi.

## Scope V1

### Tersedia

| Area | Status | Catatan |
|---|---|---|
| Login Admin dan Mentor | Tersedia | Santri diarahkan ke halaman arsip |
| Dashboard Admin | Tersedia | Insight operasional, bukan duplikasi statistik |
| Direktori Santri | Tersedia | Search, filter, sort, grid, paged architecture |
| Direktori Mentor | Tersedia | List mentor, ID mentor, jumlah binaan, edit/hapus |
| Binaan | Tersedia | Group mentor, santri belum dibina, transfer |
| Approval Queue | Tersedia | Pendaftaran mentor dan transfer mentor |
| Rekap Ibadah | Tersedia | Monitoring keterisian catatan |
| Detail Santri Mentor | Tersedia | Hafalan, tilawah, sholat, biodata via ikon |
| Laporan PDF | Tersedia | Admin dan Mentor, memakai identitas pondok |
| Riwayat Aktivitas | Tersedia | Inbox aktivitas lokal |
| Preferensi Aplikasi | Tersedia | Tema, aksen, font, bahasa, notifikasi aktivitas |

### Diarsipkan

| Area | Status | Alasan |
|---|---|---|
| Dashboard Santri | Diarsipkan | Mengikuti kebijakan zero gadget |
| Register publik santri | Diarsipkan | Akun santri dikelola admin/mentor |

### Segera Hadir atau Future Scope

| Area | Status | Catatan |
|---|---|---|
| Push notification OS | Future | V1 hanya riwayat aktivitas lokal |
| Backend cloud production | Future | V1 memakai repository lokal persisten |
| Login biometrik | Segera hadir | Ditampilkan disabled agar tidak menyesatkan |
| Modul keuangan | Disembunyikan/Future | Tidak masuk V1 |
| Pengumuman | Future | Permission ada, modul belum aktif |

## Alur Approval yang Harus Dipahami

### Pendaftaran Santri oleh Mentor

1. Mentor membuka `Ajukan Santri Baru`.
2. Mentor mengisi data inti yang sama arah datanya dengan form admin:
   - nama
   - gender
   - target hafalan
   - tempat/tanggal lahir
   - nomor HP
   - kabupaten/kota Sumatera Barat
   - kecamatan
   - alamat detail
   - wali
   - tahun masuk
3. Pengajuan masuk ke `Antrean Persetujuan`.
4. Admin meninjau data inti.
5. Jika disetujui, santri aktif dan masuk bimbingan mentor pengaju.
6. Jika ditolak, data tidak menjadi santri aktif.

### Transfer Mentor

1. Mentor mengajukan transfer dari kartu santri binaan.
2. Santri tetap berada di mentor lama selama belum disetujui.
3. Pengajuan masuk ke `Antrean Persetujuan`.
4. Admin menyetujui atau menolak.
5. Jika disetujui, `mentorId` santri berubah ke mentor tujuan.

Alasan desain:

- Menghindari perpindahan sepihak.
- Admin tetap menjadi final authority.
- Semua perpindahan tercatat sebagai aktivitas.

## QA Checklist untuk Pembimbing

### Admin

| Halaman | Yang Dicek | Status Harapan |
|---|---|---|
| Overview | Insight operasional tampil | Tidak mengulang statistik header |
| Approval Queue | Filter dan search antrean | Pendaftaran/transfer jelas |
| Direktori Santri | Search, sort, filter | Tidak overflow mobile |
| Rekap Ibadah | Periode dan follow-up | Copy netral, bukan penilaian |
| Direktori Mentor | List mentor dan aksi | ID mentor terlihat |
| Binaan | Group mentor dan santri | Transfer tersedia sesuai izin |
| Monitoring | Distribusi binaan | Tidak ada ranking/performa |
| Sistem | Identitas Pondok dan Akses | Zero gadget jelas |
| Riwayat Aktivitas | Search/filter/grouping | Bukan push notification |

### Mentor

| Halaman | Yang Dicek | Status Harapan |
|---|---|---|
| Overview | Ringkasan bimbingan | Tidak ada klaim berlebihan |
| Bimbingan | Kartu santri | Ada affordance detail |
| Detail Santri | Hafalan/Tilawah/Sholat | Fokus pembinaan |
| Biodata | Dibuka dari ikon kanan atas | Tidak menjadi tab utama |
| Ajukan Santri Baru | Form data inti | Masuk approval admin |
| Transfer Mentor | Pilih mentor tujuan | Masuk approval admin |
| Laporan Bimbingan | Minggu ini dan Catatan | Monitoring, bukan performa |
| FAQ | Copy V1 | Selaras dengan approval queue dan scope lokal V1 |

### Dark dan Light Mode

| Area | Risiko | Status Harapan |
|---|---|---|
| Modal dan bottom sheet | Surface terlalu transparan | Memakai modal/control surface |
| Sticky action button | Kontras tidak konsisten | Tidak ada balok terang/gelap janggal |
| Input dan search | Double layer/border | Satu surface jelas |
| Bottom navigation | Curved nav | Tetap penuh dan tidak jitter berlebihan |

## Verifikasi Terakhir

Perintah validasi terakhir yang sudah lulus:

```powershell
$env:APPDATA=(Get-Location).Path
$env:LOCALAPPDATA=(Get-Location).Path
$env:DART_SUPPRESS_ANALYTICS='true'
C:\tools\flutter\bin\flutter.bat analyze --no-pub
C:\tools\flutter\bin\flutter.bat test --no-pub --reporter expanded
C:\tools\flutter\bin\flutter.bat build web --no-pub --no-web-resources-cdn
```

Hasil terakhir:

- `flutter analyze --no-pub`: no issues
- full test suite: `94` tests passed
- web build: sukses
- server lokal `http://127.0.0.1:8091/`: status `200`, title `SmartSantren`

Catatan build:

- Masih ada warning WASM dari dependency `image-4.5.4`.
- Warning tersebut tidak berasal dari kode aplikasi dan tidak menggagalkan build web.

## Kalimat Penutup Demo

> SmartSantren V1 diposisikan sebagai sistem operasional pondok untuk admin dan mentor. Santri tetap menjadi pusat data, tetapi tidak memakai aplikasi langsung karena mengikuti kebijakan zero gadget. V1 ini sudah fokus pada pengelolaan santri, approval, pembinaan, catatan ibadah, laporan, dan riwayat aktivitas lokal. Backend production dan push notification OS menjadi fase berikutnya.

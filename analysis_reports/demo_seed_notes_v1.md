# SmartSantren V1 Seed Data Notes

Tanggal: 12 Juni 2026

Dokumen ini dipakai untuk menjaga demo tetap rapi ketika local persistence sudah pernah berubah karena QA.

## Prinsip Demo Data

- Data demo tidak harus selalu kembali ke angka seed awal.
- Perubahan data setelah QA justru bisa dipakai untuk menunjukkan persistence lokal.
- Jika pembimbing butuh demo yang sangat terprediksi, mulai dari seed bersih.
- Jika pembimbing ingin melihat korelasi admin-mentor, pakai state yang sudah punya aktivitas/pengajuan.

## Seed Utama

Seed awal berada di:

`lib/features/mentor/data/datasources/mock_santri_datasource.dart`

Isi penting:

| Data | Keterangan |
|---|---|
| Admin Pusat | Akun utama admin |
| Mentor Demo | Akun utama mentor demo |
| Santri demo | Role santri tetap ada, tetapi direct access diarsipkan |
| Mentor reguler | Dipakai untuk direktori mentor, binaan, transfer, dan monitoring |
| Santri reguler | Dipakai untuk direktori santri, rekap, dan assignment |
| Santri tanpa pembimbing | Dipakai untuk demo `Belum Dibina` dan tambah bimbingan |

## Akun Login Demo

| Role | Email Login | Catatan |
|---|---|---|
| Admin | `admin@smartsantren.id` | Masuk sebagai Admin Pusat |
| Mentor | `mentor@smartsantren.id` | Alias login ke Mentor Demo |
| Santri | `santri@smartsantren.id` | Masuk ke halaman arsip zero gadget |

Password demo: `password123`.

## State yang Cocok untuk Presentasi

### State Bersih

Gunakan state bersih bila ingin alur demo terkontrol:

1. Admin login.
2. Tunjukkan santri belum dibina.
3. Mentor mengajukan santri baru.
4. Admin approve.
5. Mentor input catatan.
6. Admin lihat rekap.

Kelebihan:

- Mudah dijelaskan.
- Angka dan kondisi lebih terprediksi.
- Cocok untuk pembimbing yang ingin melihat alur dari nol.

Risiko:

- Butuh reset local storage sebelum demo.

### State Setelah QA

Gunakan state existing bila ingin menunjukkan aplikasi memang menyimpan perubahan:

1. Admin login.
2. Tunjukkan aktivitas/notifikasi yang sudah ada.
3. Tunjukkan approval yang pernah diproses.
4. Tunjukkan data santri yang sudah punya catatan.

Kelebihan:

- Menunjukkan persistence lokal.
- Terlihat lebih hidup.

Risiko:

- Angka header bisa berbeda dari dokumen seed.
- Antrean bisa kosong bila semua sudah diproses.

## Cara Menjelaskan Jika Angka Berbeda

Kalimat yang disarankan:

> Angka pada dashboard mengikuti data lokal yang sudah tersimpan. Karena aplikasi ini sudah pernah dipakai QA, jumlah santri, mentor, antrean, atau notifikasi bisa berbeda dari seed awal.

## Hal yang Jangan Dijanjikan

- Jangan menyebut data demo sebagai data pondok nyata.
- Jangan menyebut notifikasi sebagai push notification OS.
- Jangan menyebut dashboard santri sebagai fitur aktif V1.
- Jangan menyebut rekap ibadah sebagai penilaian kualitas ibadah.
- Jangan menyebut transfer mentor sebagai perpindahan langsung dari mentor tanpa kontrol admin.

## Alur Reset untuk Developer

Repository memiliki helper `resetToSeedData()` untuk konteks test/debug. Untuk demo UI biasa, reset sebaiknya dilakukan dari mekanisme debug/developer, bukan dari alur pengguna umum.

Jika reset manual dibutuhkan sebelum presentasi, lakukan dengan hati-hati karena akan menghapus perubahan demo lokal.

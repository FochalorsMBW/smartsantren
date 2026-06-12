# SmartSantren V1 Demo Checklist

Tanggal: 12 Juni 2026

Tujuan demo: menunjukkan SmartSantren V1 sebagai sistem operasional Admin dan Mentor dengan kebijakan zero gadget untuk santri.

## Sebelum Demo

- Jalankan aplikasi di `http://127.0.0.1:8091/`.
- Gunakan browser normal jika ingin menguji download PDF.
- Siapkan akun:
  - Admin: `admin@smartsantren.id` / `password123`
  - Mentor: `mentor@smartsantren.id` / `password123`
  - Santri: `santri@smartsantren.id` / `password123`
- Jika angka dashboard berbeda dari dokumen, jelaskan bahwa data mengikuti local persistence dari QA.

## Demo Admin

1. Login sebagai Admin.
2. Tunjukkan header `Admin Pusat`.
3. Jelaskan badge atas:
   - jumlah santri
   - jumlah mentor
   - status sistem
4. Tunjukkan Dashboard.
5. Tekankan insight operasional:
   - `Belum Dibina`
   - `Antrean Persetujuan`
   - `Catatan Perlu Dicek`
   - `Beban Mentor`

Kalimat kunci:

> Header hanya konteks ringkas. Dashboard bawah berisi pekerjaan operasional admin yang perlu ditindaklanjuti.

## Demo Approval

1. Klik `Antrean Persetujuan` atau `Lihat semua`.
2. Tunjukkan filter antrean.
3. Jelaskan dua jenis pengajuan:
   - pendaftaran santri baru oleh mentor
   - transfer mentor
4. Jika ada pengajuan, buka detailnya.
5. Tunjukkan data inti santri atau tujuan transfer.

Kalimat kunci:

> Mentor boleh mengajukan, tetapi Admin tetap menjadi final authority sebelum santri aktif atau berpindah mentor.

## Demo Direktori dan Rekap

1. Buka tab Santri.
2. Tunjukkan Direktori Santri:
   - search
   - filter
   - sort
   - grid santri
3. Buka `Rekap Ibadah`.
4. Tunjukkan filter periode.

Kalimat kunci:

> Rekap Ibadah membaca keterisian catatan, bukan menilai kualitas ibadah santri.

## Demo Mentor Admin

1. Buka tab Mentor.
2. Tunjukkan Direktori Mentor.
3. Tunjukkan Binaan.
4. Tunjukkan Monitoring.

Kalimat kunci:

> Monitoring tidak membandingkan mentor secara personal. Fungsinya melihat distribusi binaan dan kebutuhan penyeimbangan.

## Demo Sistem

1. Buka Sistem.
2. Tunjukkan `Identitas Pondok`.
3. Tunjukkan `Hierarki & Akses`.

Kalimat kunci:

> Identitas Pondok dipakai untuk laporan resmi. Akses santri langsung diarsipkan mengikuti kebijakan zero gadget.

## Demo Mentor

1. Logout Admin.
2. Login sebagai Mentor.
3. Tunjukkan Overview Mentor.
4. Buka Bimbingan.
5. Pilih salah satu santri.
6. Tunjukkan Detail Santri:
   - Hafalan
   - Tilawah
   - Sholat
7. Klik ikon biodata kanan atas bila perlu.
8. Tunjukkan tombol input catatan.

Kalimat kunci:

> Detail Santri difokuskan untuk aktivitas pembinaan. Biodata tetap tersedia, tetapi tidak menjadi tab utama.

## Demo Laporan

1. Di Mentor, buka `Laporan Bimbingan`.
2. Tunjukkan `Minggu ini` dan `Catatan`.
3. Jika memungkinkan, klik ekspor PDF.
4. Login Admin lagi bila ingin menunjukkan `Laporan & Ekspor`.

Kalimat kunci:

> Laporan V1 bersifat lokal/PDF dan memakai data operasional yang sudah dicatat di aplikasi.

## Demo Zero Gadget

1. Login sebagai Santri.
2. Pastikan diarahkan ke halaman `Akses Santri Diarsipkan`.

Kalimat kunci:

> Santri tetap menjadi pusat data, tetapi tidak memakai aplikasi langsung pada V1.

## Batasan yang Harus Jujur Disampaikan

- Belum backend cloud production.
- Notifikasi masih riwayat aktivitas lokal, bukan push OS.
- Login biometrik masih `Segera hadir`.
- Dashboard santri disimpan sebagai modul future, bukan jalur aktif.
- Data demo bukan data pesantren nyata.

## Penutup

> SmartSantren V1 fokus pada operasional Admin dan Mentor: pengelolaan santri, approval, pembinaan, catatan hafalan/tilawah/sholat, laporan, dan riwayat aktivitas. Akses santri langsung diarsipkan agar tetap selaras dengan kebijakan zero gadget.

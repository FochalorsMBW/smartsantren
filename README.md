# SmartSantren

Platform manajemen operasional pesantren untuk monitoring progres santri secara real-time. Dibangun menggunakan Flutter dengan fokus pada kemudahan penggunaan bagi Santri, Mentor, dan Administrator.

## Fitur Utama

### 1. Panel Santri
- **Monitoring Hafalan**: Pantau progres hafalan Al-Qur'an per surah.
- **Catatan Tadarus**: Pencatatan aktivitas tadarus harian dengan target khatam.
- **Checklist Ibadah**: Monitoring sholat 5 waktu harian.
- **Riwayat**: Melihat histori setoran dan perkembangan ibadah.

### 2. Panel Mentor (Ustadz/Ustadzah)
- **Manajemen Bimbingan**: Kelola daftar santri bimbingan dalam satu tampilan.
- **Input Setoran**: Form cepat untuk mencatat hafalan santri saat sesi tatap muka.
- **Monitoring Kedisiplinan**: Melihat konsistensi ibadah santri bimbingan.
- **Laporan PDF**: Generate rekap perkembangan santri untuk laporan ke wali murid.

### 3. Panel Administrator
- **Manajemen Data**: Pengelolaan data santri dan mentor (tambah, edit, hapus).
- **Distribusi Santri**: Plotting atau penugasan santri ke mentor tertentu.
- **Izin Akses**: Pengaturan hak akses fitur untuk tiap peran (Role-based access).
- **Rekapitulasi**: Laporan menyeluruh aktivitas hafalan dan ibadah di pesantren.

---

## Solarium Design System

Aplikasi ini menggunakan **Solarium Design System**, sebuah standar UI berbasis Material 3 yang disesuaikan untuk nuansa pesantren:
- Dominasi warna Hijau Deep (`#1B5E20`).
- Mendukung Mode Gelap dan Terang.
- Layout adaptif untuk Mobile, Tablet, maupun Desktop.
- Loading state menggunakan Shimmer (Skeletonizer) untuk pengalaman user yang lebih mulus.

---

## Struktur Folder

```
lib/
├── core/
│   ├── access/          # Manajemen izin & role (AccessCubit)
│   ├── theme/           # Konfigurasi tema Solarium
│   └── widgets/         # Komponen UI global (Card, Field, dll)
├── features/
│   ├── admin/           # Dashboard & manajemen admin
│   ├── auth/            # Sistem Login & autentikasi
│   ├── mentor/          # Fitur khusus pembina/mentor
│   └── santri/          # Tampilan progres bimbingan santri
└── main.dart
```

**State Management:** Flutter BLoC (Cubit)

---

## Panduan Instalasi

### Prasyarat
- Flutter SDK (versi terbaru direkomendasikan)
- IDE (VS Code / Android Studio)

### Langkah-langkah
1. Clone repositori:
   ```bash
   git clone https://github.com/FochalorsMBW/smartsantren.git
   ```
2. Masuk ke direktori:
   ```bash
   cd smartsantren
   ```
3. Install package:
   ```bash
   flutter pub get
   ```
4. Jalankan aplikasi:
   ```bash
   flutter run
   ```

---

## Tech Stack
- **Framework**: Flutter
- **State Management**: BLoC/Cubit
- **Database/Backend**: Firebase (Core, Auth, Firestore)
- **Typography**: Plus Jakarta Sans
- **Laporan**: PDF Printing library

---

## Lisensi & Hak Cipta
Project ini dikembangkan untuk memodernisasi manajemen data di lingkungan pesantren.
© 2025 SmartSantren.

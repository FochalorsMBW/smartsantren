## IA & Navigasi Global SmartSantren

### 1. Peran & Tujuan Utama

- **Admin**
  - Mengelola data santri & mentor.
  - Melakukan plotting santri–mentor.
  - Melihat rekap ibadah & performa mentor.
  - Mengelola konfigurasi sistem pondok.
- **Mentor**
  - Memantau santri bimbingan.
  - Mencatat setoran hafalan.
  - Mengevaluasi ibadah & hafalan mingguan.
  - Mengekspor rapor untuk wali.
- **Santri**
  - Mencatat ibadah hari ini (sholat, tadarus).
  - Memantau progres hafalan & target.
  - Melihat riwayat setoran & rapor.

---

### 2. Alur Masuk Aplikasi (Login → Dashboard)

- **Layar: Login**
  - Path: `lib/features/auth/presentation/pages/login_page.dart`
  - Aksi utama:
    - Login dengan email & password.
    - (Opsional) Login biometrik.
  - Hasil:
    - `AuthCubit` menghasilkan `Authenticated(user, token)` dengan `user.role` salah satu dari:
      - `admin`
      - `mentor`
      - `santri`

- **Router utama setelah login**
  - Path: `lib/main.dart` (`SmartSantrenApp`)
  - Logika:
    - `AuthState`:
      - `Authenticated` + `role == admin` → `AdminDashboardPage`
      - `Authenticated` + `role == mentor` → `MentorDashboardPage`
      - `Authenticated` + `role == santri` → `SantriDashboardPage`
      - Lainnya → `LoginPage`

**Keputusan IA:**  
Untuk versi sekarang, **setiap role langsung ke dashboard masing-masing**. `MainNavigationPage` hanya dipertahankan untuk skenario multi-role (misalnya super-user) dan tidak digunakan sebagai default.

---

### 3. IA per Role – Struktur Halaman & Navigasi

#### 3.1. Admin

**Halaman utama:**
- `AdminDashboardPage`  
  Path: `lib/features/admin/presentation/pages/admin_dashboard_page.dart`

**Struktur internal (menu samping & drawer):**

- **Overview**
  - Ringkasan metrik (Total Santri, Total Mentor, Total Pengguna, Status Sistem).
  - Quick Actions.
  - Queue Pendaftaran (contoh daftar calon santri/mentor).

- **Data Santri**
  - Sub-menu:
    - **Daftar & Registrasi**
      - Halaman: `RegisteredSantriManagementScreen`
      - Fungsi:
        - Lihat daftar santri terdaftar.
        - Tambah/edit/hapus santri.
        - Cari/filter santri.
    - **Rekapitulasi Ibadah**
      - Halaman: internal slivers di `AdminDashboardPage`.
      - Fungsi:
        - Visualisasi statistik hafalan, sholat, tadarus seluruh santri.

- **Data Mentor**
  - Sub-menu:
    - **Direktori Mentor**
      - Halaman: internal slivers di `AdminDashboardPage` + `MentorListItem`.
      - Fungsi:
        - Lihat daftar mentor.
        - Cari/filter mentor (gender, abjad).
        - Edit data mentor (via `EditMentorScreen`).
        - Hapus mentor.
    - **Santri Binaan**
      - Halaman: `SantriManagementScreen`
      - Fungsi:
        - Melihat dan mengatur santri per mentor.
        - Plotting santri ↔ mentor.
    - **Performa**
      - Halaman: internal slivers (Performa Mentor).
      - Fungsi:
        - Ringkasan aktivitas & kehadiran mentor.

- **Pengaturan**
  - Halaman: Settings slivers (Profil Pondok, Akses & Sistem, Aplikasi & Tampilan).
  - Fungsi:
    - Mengubah nama pondok, alamat, kontak.
    - Mengatur mode gelap, warna aksen.
    - Tempat masa depan untuk pengaturan admin/log aktivitas.

**Navigasi umum Admin:**
- Masuk sebagai Admin → `AdminDashboardPage` pada tab **Overview**.
- Pindah antar sub-menu via:
  - Sidebar (desktop) atau Drawer (mobile).
  - Quick Actions dan link seperti “Lihat Semua” yang mengubah `activeMenu`.

---

#### 3.2. Mentor

**Halaman utama:**
- `MentorDashboardPage`  
  Path: `lib/features/mentor/presentation/pages/mentor_dashboard_page.dart`

**Struktur menu (drawer & internal state):**

- **Overview**
  - Ringkasan:
    - Total santri bimbingan.
    - Setoran minggu ini.
    - Rata-rata nilai.
  - Aksi cepat:
    - Tambah santri.
    - Input setoran cepat.
  - Daftar \"Santri Prioritas\" (yang paling perlu diperhatikan).

- **Bimbingan Santri**
  - Sub-menu:
    - **Daftar Bimbingan**
      - Fungsi:
        - List semua santri bimbingan.
        - Pencarian (nama/target hafalan).
        - Navigasi ke `SantriDetailPage`.
    - **Penerimaan Setoran**
      - Fungsi:
        - Riwayat setoran hafalan.
        - Filter: periode (7 hari/30 hari/semua), santri tertentu, tipe setoran.

- **Laporan & Evaluasi**
  - Sub-menu:
    - **Evaluasi Mingguan**
      - Fungsi:
        - Ringkasan progres hafalan & ibadah per santri untuk 7 hari terakhir.
        - Highlighter \"Perlu perhatian\".
    - **Rapor Ibadah**
      - Fungsi:
        - Ringkasan ibadah & hafalan per santri dalam bentuk kartu.
        - Tombol **Ekspor PDF** (Mentor report) via `PdfGenerator.generateMentorReport`.

**Navigasi umum Mentor:**
- Masuk sebagai Mentor → `MentorDashboardPage` tab **Overview**.
- Pindah antar area dengan Drawer (mobile) dan AppBar actions.
- Flow utama:
  - Overview → klik santri prioritas → `SantriDetailPage`.
  - Overview / Daftar Bimbingan → Input Setoran (dialog/bottom sheet).

---

#### 3.3. Santri

**Halaman utama:**
- `SantriDashboardPage`  
  Path: `lib/features/santri/presentation/pages/santri_dashboard_page.dart`

**Struktur tab internal (Hafalan/Tadarus/Sholat/dll.)**

- **Tab Hafalan**
  - Menampilkan:
    - Target aktif hafalan.
    - Progress kumulatif (%).
    - Riwayat setoran hafalan.
  - Aksi:
    - Melihat detail setoran tertentu (jika tersedia).

- **Tab Tadarus**
  - Menampilkan:
    - Progress tadarus (berapa % dari target).
    - Riwayat bacaan.
  - Aksi:
    - Tombol \"Catat Bacaan Hari Ini\" → buka `SantriTadarusDialog`.

- **Tab Sholat**
  - Menampilkan:
    - Stat cards tentang kedisiplinan sholat.
    - Checklist sholat wajib hari ini (Subuh sampai Isya).
  - Aksi:
    - Tombol \"Lapor Sholat Sunnah\" → buka `SantriSholatDialog`.

**Navigasi umum Santri:**
- Masuk sebagai Santri → `SantriDashboardPage` default tab (perlu ditetapkan, di plan diarahkan ke konsep \"Hari Ini\" yang menggabungkan informasi penting dari Hafalan/Tadarus/Sholat).\n+

---

### 4. Label & Terminologi Standar

Untuk mengurangi ketidakjelasan, berikut istilah utama yang harus dipakai konsisten di seluruh UI:

- **Setoran Hafalan**: catatan sesi hafalan santri kepada mentor.\n- **Tadarus**: bacaan Al-Qur'an di luar setoran hafalan.\n- **Rekap Ibadah**: ringkasan statistik ibadah (sholat, tadarus, hafalan) di level Admin.\n- **Rapor Ibadah**: laporan yang diekspor (PDF) berisi ringkasan ibadah per santri.\n- **Evaluasi Mingguan**: ringkasan performa ibadah & hafalan santri selama 7 hari.\n- **Performa Mentor**: ringkasan aktivitas dan kehadiran mentor.\n- **Santri Bimbingan**: santri yang terikat dengan seorang mentor tertentu.\n- **Santri Tanpa Mentor**: santri yang belum ditugasi mentor.\n+

Istilah ini menjadi referensi untuk:
- Judul halaman (SliverAppBar, AppBar).
- Label menu di Drawer/Sidebar.
- Judul section dan kartu.

---

### 5. Ringkasan Perubahan IA yang Diusulkan

- Peran tetap: Admin / Mentor / Santri; **tiap role punya dashboard sendiri** sebagai landing page.\n- `MainNavigationPage` tidak dipakai untuk user biasa; hanya untuk skenario multi-role khusus.\n- Menu di Admin & Mentor dibersihkan menjadi kelompok yang jelas:\n  - Admin: Overview, Data Santri, Data Mentor, Rekap & Performa, Pengaturan.\n  - Mentor: Overview, Bimbingan Santri, Laporan & Evaluasi.\n  - Santri: Hari Ini (konsep agregat), Hafalan, Tadarus, Sholat (dan riwayat jika perlu).\n- Kamus istilah UI dibuat dan akan dijadikan acuan ketika mengganti copy di file-file UI terkait.\n+


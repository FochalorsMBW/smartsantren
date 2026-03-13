## Admin Dashboard Layout Blueprint

### 1. Tujuan Halaman

- Memberikan **gambaran eksekutif** kondisi pesantren (santri, mentor, ibadah, sistem) dalam sekali lihat.
- Menyediakan **3–4 aksi tercepat** yang paling sering dilakukan admin.
- Menjadi pintu masuk ke manajemen data santri, data mentor, plotting, dan laporan.

---

### 2. Struktur Global (Desktop vs Mobile)

#### 2.1. Desktop

- **Kiri:** Sidebar tetap (`Admin Panel` + menu).
- **Kanan (utama):** `CustomScrollView` dengan:
  1. `SliverAppBar` (hero + status).
  2. Slivers konten sesuai `activeMenu`.

#### 2.2. Mobile

- Drawer (akses via ikon menu di AppBar).
- Konten utama tetap `CustomScrollView`:
  1. `SliverAppBar` dengan tombol menu.
  2. Slivers konten sesuai `activeMenu`.

---

### 3. Layout Overview Tab (default)

**Tujuan:** Ringkas, actionable, dan jadi \"dashboard utama\".

#### 3.1. SliverAppBar – Hero Section

- **Ketinggian:** ±200dp, dengan background gradien Solarium hijau.
- **Isi utama:**
  - Salam: \"Assalamu'alaikum\" + nama admin (bisa dari `AuthCubit` di masa depan).
  - **Ringkasan cepat** (teks pendek, bukan paragraf panjang), contoh bullet:
    - `• 5 santri baru belum punya mentor.`
    - `• 2 mentor mendekati batas kuota binaan.`
  - Indikator status sistem (lampu hijau kecil) tetap, menandakan \"Sistem Aktif\".
- **Aksi di AppBar:**
  - Tombol notifikasi.
  - Switch tema (dark/light).
  - Tombol Export (PDF rekap santri).
  - Avatar + menu profil/logout.

#### 3.2. Section A – Stat Cards

- **Susunan (desktop):**  
  Row dengan:
  - Kartu besar: `Total Santri`.
  - Kolom samping: `Total Mentor`, `Total Pengguna`, `Status Sistem`.
- **Susunan (mobile):**  
  Dua baris kartu:
  - Baris 1: `Total Santri`, `Total Mentor`.
  - Baris 2: `Total Pengguna`, `Status Sistem`.
- **Isi setiap kartu:**
  - Ikon (gunakan ikon semantik: people, supervisor, shield).
  - Angka besar (32pt).
  - Label kecil.
  - (Optional) icon kecil di pojok kanan atas untuk menandakan link ke halaman terkait:
    - Klik `Total Santri` → buka tab \"Daftar & Registrasi\".
    - Klik `Total Mentor` → buka tab \"Direktori Mentor\".

#### 3.3. Section B – Quick Action Board

- **Judul:** `Quick Action Board`.
- **Susunan desktop:**  
  Row 3 kartu horizontal dengan lebar seimbang.
- **Susunan mobile:**  
  Kolom, 3 kartu bertumpuk.
- **3 aksi utama yang direkomendasikan:**
  1. **Tambah Santri**
     - Ikon: `Icons.person_add_alt_1_rounded`.
     - Aksi: buka dialog form tambah user (role preset ke santri).
  2. **Tambah Mentor**
     - Ikon: `Icons.person_add_alt_1`.
     - Aksi: buka dialog form tambah user (role preset ke mentor).
  3. **Santri Tanpa Mentor**
     - Ikon: `Icons.group_off`.
     - Aksi: berpindah ke tab \"Santri Binaan\" + auto-filter santri tanpa mentor.

> Catatan: \"Export Data\" & \"Pengaturan\" tidak lagi ada di Quick Action; dipindah ke AppBar/menu pengaturan.

#### 3.4. Section C – Queue Pendaftaran

- **Judul:** `Queue Pendaftaran` + tombol teks `Lihat Semua`.
- **Isi:**
  - List pendek (3–5 item) calon santri/mentor terbaru.
  - Setiap item:
    - Nama.
    - Tipe (Calon Santri / Calon Mentor).
    - Waktu antrian (relatif: \"2 jam lalu\").
- **Interaksi:**
  - Klik item → buka detail/halaman registrasi terkait (ke depannya).
  - Klik `Lihat Semua` → tab \"Daftar & Registrasi\" dengan filter/urutan sesuai.

---

### 4. Layout Tab \"Daftar & Registrasi\" (Data Santri)

**Tujuan:** Mengelola santri terdaftar dengan fokus pada pencarian dan aksi CRUD.

- **Atas:** Bar pencarian + filter simple (mis. angkatan/status jika ada).
- **Tengah:** Tabel/grid/list santri:
  - Kolom utama: Nama, ID, Mentor, Target Hafalan, Status.
  - Aksi per baris: Detail, Edit, Hapus.
- **Bawah/Empty state:**
  - Jika tidak ada santri:
    - Ilustrasi kecil + teks:
      - \"Belum ada santri terdaftar.\"
      - Tombol `Tambah Santri` (sama seperti Quick Action).

---

### 5. Layout Tab \"Direktori Mentor\" (Data Mentor)

**Tujuan:** Memudahkan admin melihat profil mentor, kuota binaan, dan melakukan tindakan (edit/hapus).

- **Header Filters:**
  - Pencarian nama/email.
  - Filter gender (Semua, Ustadz, Ustadzah).
  - Sort (A–Z/Z–A).
- **Konten: Grid kartu Mentor**
  - Per kartu:
    - Avatar dengan inisial.
    - Nama mentor.
    - Chip: \"Kuota Binaan: x/y\".
    - (Optional) status (Aktif/Nonaktif).
    - Aksi:
      - Edit (ikon pensil) → `EditMentorScreen`.
      - Hapus (ikon trash) → konfirmasi sebelum delete.

---

### 6. Layout Tab \"Santri Binaan\" (Plotting)

**Tujuan:** Fokus ke hubungan santri–mentor.

- **Atas:** Filter mentor (dropdown) + tombol `Santri Tanpa Mentor`.
- **Konten:**  
  Dua pendekatan yang bisa digabung:
  - List per mentor dengan santri binaan di dalamnya.
  - Tampilan khusus untuk \"Tanpa Mentor\" (daftar santri yang belum terikat).
- **Aksi:**  
  Dari list, admin bisa:
  - Pindah mentor santri (change assignment).
  - Lepas mentor (set `mentorId` null).

---

### 7. Layout Tab \"Rekapitulasi Ibadah\"

**Tujuan:** Memberi \"dashboard ibadah\" dari seluruh santri untuk admin.

- **Header:**
  - Judul: `Rekapitulasi Ibadah`.
  - Subjudul: Jelaskan cakupan data (mis. \"Minggu terakhir\" atau \"30 hari terakhir\").
- **Konten:**
  - 2–3 kartu metrik ringkasan (mis. rata-rata efisiensi hafalan, kehadiran sholat, rating mentor).
  - Satu grafik utama (bar chart) dengan:
    - Sumbu X: hari (Sen–Min).
    - Sumbu Y: persentase (%).
    - Tooltip menjelaskan jenis metrik (Hafalan/Sholat/Tadarus) secara eksplisit.

---

### 8. Layout Tab \"Performa Mentor\"

**Tujuan:** Menilai performa tiap mentor secara ringkas.

- **Konten utama: List kartu Mentor**
  - Di setiap kartu:
    - Avatar + nama mentor.
    - Badge rating (bintang + nilai, mis. 4.8).
    - Tiga KPI:
      - Jumlah sesi (periode tertentu).
      - Presensi (%).
      - Skor keseluruhan.
    - Progress bar horizontal untuk presensi (0–100%).
    - (Opsional) badge \"Butuh pembinaan\" jika di bawah threshold.

---

### 9. Layout Tab \"Pengaturan Sistem\"

**Tujuan:** Mengelola profil pondok, akses & log, serta preferensi tampilan.

- **Section 1 – Profil Pondok**
  - Nama pondok (editable, men-trigger dialog).
  - Alamat, website & kontak (untuk versi mendatang).
- **Section 2 – Akses & Sistem**
  - Manajemen Admin (future).
  - Log Aktivitas (future).
  - Mode Perawatan (switch, dengan konfirmasi & penjelasan dampak).
- **Section 3 – Aplikasi & Tampilan**
  - Mode Gelap (switch).
  - Warna Aksen (preview circle; nanti bisa ada pemilih warna).
  - Mode Perawatan (switch duplikat sebaiknya dihilangkan atau digabung ke Section 2).

---

### 10. Prinsip Interaksi & Visual Khusus Admin

- **Prioritas pandangan pertama:**  
  Header + stat cards + quick actions harus menjawab:\n  - Berapa banyak santri/mentor yang perlu perhatian?\n  - Apa tiga hal yang bisa saya lakukan sekarang?\n- **Konsistensi:**  
  Kartu stat, quick actions, dan list item menggunakan pola Solarium Card yang seragam.\n- **Safety:**  
  Tindakan destruktif (hapus user/santri) selalu melalui dialog konfirmasi dengan copy yang jelas.\n- **Scannability:**  
  Gunakan baris teks pendek, bullet, dan chip status untuk memudahkan scanning visual di data yang banyak.\n+


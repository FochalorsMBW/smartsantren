## Mentor Dashboard Layout Blueprint

### 1. Tujuan Halaman Mentor

- Menjawab pertanyaan: **“Santri mana yang paling perlu saya perhatikan hari ini?”**
- Mempermudah **input setoran** dan meninjau riwayatnya.
- Menyajikan **evaluasi mingguan** dan **rapor ibadah** dengan jelas.

---

### 2. Struktur Global (MentorDashboardPage)

- Halaman utama: `MentorDashboardPage` → `_MentorDashboardView`.
- Navigasi utama:
  - Drawer (mobile) dengan menu:
    - Overview
    - Bimbingan Santri
      - Daftar Bimbingan
      - Penerimaan Setoran
    - Laporan & Evaluasi
      - Evaluasi Mingguan
      - Rapor Ibadah
  - Action di AppBar:
    - Notifikasi
    - Profil/Logout
    - Switch light/dark theme.

---

### 3. Overview Tab – \"Santri Prioritas\" & Aksi Cepat

#### 3.1. SliverAppBar – Hero Mentor

- Salam personal:  
  `Marhaban, {Nama Mentor}!` (gunakan helper `_getMentorGreetingName`).
- Badge role: `Mentor · SmartSantren`.
- Ringkasan:
  - `X` santri bimbingan.
  - `Y` sesi setoran minggu ini.
  - Rata-rata nilai setoran (A/B/C).

#### 3.2. Stat Cards

- Tiga kartu ringkasan (horizontal di desktop, 2x2 di mobile jika perlu):
  - `Total Santri Bimbingan`.
  - `Setoran Minggu Ini`.
  - `Rata-rata Nilai`.

#### 3.3. Quick Actions

- Dua tombol utama:
  1. **Tambah Santri**
     - Buka `MentorAddSantriDialog`.
  2. **Input Setoran Cepat**
     - Buka bottom sheet pemilihan santri prioritas → lanjut ke alur input setoran.

#### 3.4. Santri Prioritas

- Section `Santri Perlu Perhatian`:
  - Ambil 3–5 santri dengan skor prioritas tertinggi (berdasarkan:
    - Lama tidak setoran.
    - Ketaatan sholat rendah.
    - Progres hafalan stagnan).
  - Tiap kartu santri:
    - Nama.
    - Target aktif.
    - Badge alasan: \"7 hari tanpa setoran\" / \"Sholat < 70%\".
    - Tombol kecil \"Input Setoran\" yang langsung membuka dialog untuk santri tersebut.

---

### 4. Alur Input Setoran – 4 Langkah Jelas

Tujuan: Mentor tahu dia sedang di langkah mana, dan apa yang terjadi setelah submit.

**Langkah 1 – Pilih Santri**
- Tampilan:
  - List santri dengan:
    - Nama.
    - Target hafalan.
    - Indikator prioritas (jika ada).
- Default pilihan:
  - Jika alur dimulai dari prioritas, pilih santri itu.
  - Jika dari Quick Action, default ke santri teratas di prioritas.

**Langkah 2 – Pilih Jenis Setoran**
- Opsi: `Ziyadah`, `Muroja'ah`, (opsional: `Ujian`).
- Pakai segmented control / radio horizontal.
- Teks bantuan singkat:
  - `Ziyadah` – hafalan baru.
  - `Muroja'ah` – pengulangan hafalan.

**Langkah 3 – Surah & Ayat**
- Komponen:
  - Picker surah (searchable).
  - Input Start Ayat & End Ayat (validasi: end ≥ start).
  - (Opsional) highlight jika di luar target aktif.

**Langkah 4 – Nilai & Catatan**
- Input:
  - Grade huruf (A/B/C/D) – bisa pakai chip.
  - Catatan teks (opsional).
  - Jenis tambahan (contoh: \"Butuh penguatan tajwid\").

**Konfirmasi & Feedback**
- Setelah submit:
  - Update via `MentorCubit.updateSantriProgress`.
  - Beri feedback:
    - Toast: `Setoran untuk {NamaSantri} berhasil disimpan`.
    - Tombol sekunder (dalam toast atau bottom sheet): `Lihat di Penerimaan Setoran`.

---

### 5. Daftar Bimbingan – Manajemen Santri

**Tujuan:** Menjadi \"index\" santri bimbingan dengan pencarian dan navigasi cepat.

- **Filter & Pencarian:**
  - Search bar di atas list:
    - Placeholder: `Cari nama atau target hafalan...`.
    - Debounce 300–500ms (sudah ada `EasyDebounce`).
  - (Opsional) filter tambahan:
    - Hanya santri dengan badge \"Perlu perhatian\".

- **List Item:**
  - Foto / inisial.
  - Nama santri.
  - Target aktif + persentase hafalan.
  - Badge kecil jika:
    - Lama tidak setoran.
    - Sholat rendah.
  - Aksi:
    - Tap item → `SantriDetailPage`.
    - Tombol kecil `+` untuk langsung buka dialog Input Setoran.

---

### 6. Penerimaan Setoran – Riwayat Terkurasi

**Tujuan:** Mentor bisa melihat semua setoran terbaru dengan filter kuat tapi tidak membingungkan.

- **Header:**
  - Judul: `Penerimaan Setoran`.
  - Subjudul: `Riwayat setoran hafalan dari santri bimbingan`.

- **Filter Chip (3 kelompok):**
  1. **Periode**
     - Semua / 7 Hari / 30 Hari.
  2. **Santri**
     - Semua santri.
     - Setiap santri sebagai chip (nama depan).
  3. **Tipe Setoran**
     - Semua tipe.
     - Ziyadah.
     - Muroja'ah.

- **List Item Setoran:**
  - Informasi:
    - Nama santri.
    - Surah & ayat.
    - Tanggal setoran.
    - Grade (chip warna).
  - Visual:
    - Menggunakan `SolariumCard` flat (tanpa blur), dengan accent di sisi kiri atau chip grade menonjol.

---

### 7. Evaluasi Mingguan – Gambaran Minggu Ini

**Tujuan:** Mentor dapat melihat \"kesehatan\" bimbingan per santri dalam 7 hari terakhir.

- **Konten per kartu santri:**
  - Nama + inisial.
  - Badge \"Perlu perhatian\" jika:
    - `weekSetoran < 1` atau `sholatProgress < 0.7` (kriteria jelas).
  - KPI:
    - Setoran minggu ini (jumlah sesi).
    - Ketaatan sholat (persentase).
    - Tadarus (persentase).
  - Progress bar besar untuk progres hafalan total.

- **Interaksi:**
  - Klik kartu → `SantriDetailPage` dengan tab evaluasi terpilih.

---

### 8. Rapor Ibadah – Jembatan ke PDF

**Tujuan:** Mentor bisa menyiapkan laporan untuk wali dari satu tempat.

- **Header:**
  - Judul: `Rapor Ibadah`.
  - Teks kecil: `Laporan ibadah & hafalan komprehensif per santri`.
  - Tombol `Ekspor PDF`:
    - Menggunakan `PdfGenerator.generateMentorReport(santriList, context)`.
    - Setelah berhasil, tampilkan toast + (ke depan) bottom sheet dengan opsi \"Buka PDF\" dan \"Bagikan\".

- **List per santri:**
  - Nama + target aktif.
  - Nilai rata-rata (badge).
  - Tiga stat kecil: Hafalan, Setoran, Sholat.
  - Progress bar untuk hafalan total.

---

### 9. Pola Visual & Interaksi Khusus Mentor

- **Prioritas visual:**
  - Warna accent (deep green) digunakan untuk hal positif dan highlight.
  - Warna oranye untuk badge \"Perlu perhatian\".
- **Aksi penting selalu reachable:**
  - Input Setoran tersedia di:
    - Overview (Quick Action).
    - Santri Prioritas.
    - Daftar Bimbingan.
    - Penerimaan Setoran (untuk repeat).
- **Keterbacaan di daftar panjang:**
  - Gunakan spacing vertikal cukup dan teks maksimal 2–3 baris per kartu.\n+


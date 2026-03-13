## UX Flow – Ekspor & Sharing PDF (Admin & Mentor)

### 1. Tujuan

- Menjembatani tampilan di layar dengan laporan PDF yang bisa dicetak atau dibagikan.
- Memberikan feedback yang jelas saat ekspor berhasil/gagal.

---

### 2. Titik Ekspor PDF Saat Ini

- **Admin:**
  - `AdminDashboardPage` AppBar → tombol `Export` (ikon PDF).
  - Menggunakan `PdfGenerator.generateAdminReport(santris, context)`.

- **Mentor:**
  - `MentorDashboardPage` → tab \"Rapor Ibadah\" → tombol kecil `Ekspor PDF`.
  - Menggunakan `PdfGenerator.generateMentorReport(santris, context)`.

---

### 3. Flow UX yang Diinginkan

#### 3.1. Admin – Laporan Data Administratif Santri

1. Admin berada di tab **Rekapitulasi Ibadah** atau **Overview**.
2. Klik tombol `Export` di AppBar (desktop) atau ikon PDF (mobile).
3. Muncul dialog/bottom sheet kecil (opsional, untuk filter):
   - Periode laporan (mis. `7 hari`, `30 hari`, `Semester ini`).
   - Scope (mis. `Semua santri`, `Hanya santri aktif`).
4. Admin menekan `Buat Laporan`.
5. Sistem memanggil `generateAdminReport(...)`.
6. Setelah selesai:
   - Tampilkan toast: `Laporan santri berhasil diekspor`.
   - (Opsional) tampilkan bottom sheet dengan:
     - Tombol `Buka PDF` (membuka viewer default).
     - Tombol `Bagikan` (pada mobile, jika platform mendukung).

#### 3.2. Mentor – Rapor Ibadah Santri Bimbingan

1. Mentor berada di tab **Rapor Ibadah**.
2. Melihat ringkasan statistik di layar (Hafalan, Setoran, Sholat per santri).
3. Klik tombol `Ekspor PDF`.
4. Jika data santri kosong, tampilkan empty state:
   - `Belum ada data untuk diekspor.`
5. Jika ada data:
   - Panggil `generateMentorReport(santris, context)`.
6. Setelah selesai:
   - Tampilkan toast: `Rapor ibadah berhasil diekspor`.
   - (Opsional) bottom sheet:
     - `Buka PDF`
     - `Bagikan ke wali` (sekadar nama; implementasi share bisa diatur kemudian).

---

### 4. Penamaan File & Konsistensi

- Admin report:
  - Format: `SmartSantren_LaporanSantri_<YYYYMMDD>.pdf`
- Mentor report:
  - Format: `SmartSantren_RaporMentor_<YYYYMMDD>.pdf`

Prinsip:
- Sertakan tanggal (dan jam jika perlu) agar versi laporan mudah dibedakan.
- Jika nanti ada laporan per-santri, gunakan:  
  `SmartSantren_RaporIbadah_<NamaSantri>_<YYYYMM>.pdf`.

---

### 5. Error Handling UX

- Jika terjadi error saat ekspor:
  - Gunakan `SolariumToast.showError` dengan pesan:
    - `Gagal mengekspor laporan. Periksa koneksi atau coba lagi nanti.`
  - Jangan hanya tampilkan exception mentah kepada user.


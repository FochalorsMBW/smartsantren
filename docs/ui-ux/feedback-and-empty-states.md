## Feedback & Empty State Guidelines

### 1. Jenis Feedback

1. **Inline Validation**
   - Untuk form (login, tambah santri/mentor, input setoran).
   - Pesan singkat di bawah field:
     - `Email wajib diisi`
     - `Password minimal 6 karakter`

2. **Toast (SolariumToast)**
   - Untuk aksi yang menyentuh data penting:
     - Login sukses/gagal.
     - Setoran tersimpan.
     - Data santri/mentor ditambah/dihapus.
     - Ekspor PDF berhasil/gagal.

3. **Snackbar**
   - Untuk perubahan kecil:
     - Filter direset.
     - Penyortiran diubah.

---

### 2. Pola Pesan Toast

- Format:
  - `[Aksi] untuk [Subjek] [hasil]`
- Contoh:
  - `Setoran untuk Ahmad tersimpan`
  - `Santri baru berhasil ditambahkan`
  - `Gagal mengekspor laporan. Coba lagi nanti.`

Aturan:
- Maksimal 2 baris teks.
- Hindari istilah teknis (\"HTTP 500\"), kecuali di log internal.

---

### 3. Empty States

Setiap daftar utama harus punya empty state dengan dua hal:

1. Menjelaskan **apa yang kosong**
2. Menjelaskan **apa yang bisa dilakukan**

#### 3.1. Contoh per layar

- **Admin – Daftar & Registrasi**
  - Teks:
    - `Belum ada santri terdaftar.`
    - `Mulai dengan menambah santri baru.`
  - Aksi: tombol `Tambah Santri`.

- **Admin – Performa Mentor**
  - Teks:
    - `Belum ada data performa.`
    - `Pastikan ada aktivitas setoran dan evaluasi sebelum melihat performa.`

- **Mentor – Penerimaan Setoran**
  - Teks:
    - `Belum ada setoran masuk.`
    - `Catat setoran hafalan setelah sesi bimbingan selesai.`
  - Aksi: tombol kecil `Input Setoran` yang membawa ke alur input.

- **Santri – Riwayat Setoran**
  - Teks:
    - `Belum ada setoran hafalan.`
    - `Mulai dengan menyetorkan hafalan kepada mentor.`\n+


## Santri Dashboard Layout Blueprint

### 1. Tujuan Halaman Santri

- Menjadi **“Halaman Hari Ini”** untuk santri:
  - Mencatat sholat, tadarus, dan hafalan dengan cepat.
  - Melihat progres dan target secara ringkas.
- Memberi motivasi visual (progress bar, badge, pesan singkat) bukan hanya form kering.

---

### 2. Struktur Global (SantriDashboardPage)

- Halaman utama: `SantriDashboardPage` (`lib/features/santri/presentation/pages/santri_dashboard_page.dart`).
- Saat ini sudah ada beberapa tab (Hafalan/Tadarus/Sholat). Rencana:
  - Jadikan **tab pertama** sebagai \"Hari Ini\" (agregasi).
  - Tab-tab lain boleh tetap ada sebagai layar detail:
    - `Hafalan`
    - `Tadarus`
    - `Sholat`
    - (opsional) `Riwayat`

---

### 3. Tab \"Hari Ini\" – Self-tracking Harian

#### 3.1. Hero Ringkasan

- Isi:
  - Salam singkat: `Assalamu'alaikum, {NamaSantri}`.
  - Subteks: `Bagaimana ibadahmu hari ini?`.
  - 3 indikator utama hari ini:
    - Sholat wajib (contoh: `3/5 Waktu`).
    - Tadarus (contoh: `4 halaman` atau `60% target harian`).
    - Hafalan (contoh: `1 setoran` / `10 ayat baru`).
- Visual:
  - Gunakan background gradien Solarium tipis + card ringkasan di atasnya.

#### 3.2. Section A – Checklist Sholat Wajib

- Judul: `Sholat Wajib Hari Ini`.
- Konten:
  - 5 baris (Subuh, Dzuhur, Ashar, Maghrib, Isya):
    - Ikon relevan.
    - Rakaat.
    - Checkbox/toggle untuk menandai sudah dikerjakan.
- Interaksi:
  - Satu kali tap di baris → toggle status.
  - Jika ingin detail (misal waktu atau jamaah sendiri/jamaah masjid), bisa buka dialog tambahan – tapi jangan mengganggu alur cepat.

#### 3.3. Section B – Tadarus

- Judul: `Tadarus Hari Ini`.
- Isi:
  - Progress bar tadarus terhadap target harian (misal, 4 halaman/hari atau sekian ayat).
  - Teks: `Surah terakhir: {nama} · Ayat {x}`.
- Aksi:
  - Tombol utama: `Catat Bacaan Hari Ini` → buka `SantriTadarusDialog`.
  - Setelah dialog selesai, summary di sini langsung update.

#### 3.4. Section C – Hafalan

- Judul: `Hafalan & Setoran`.
- Isi:
  - Target aktif: `Target: {surah} · {sisaAyat} ayat lagi`.
  - Progress bar kumulatif hafalan.
  - (Opsional) list kecil 1–3 setoran terbaru hari ini.
- Aksi:
  - Tombol `Lihat Riwayat Setoran` → bawa ke tab/detail Hafalan/Riwayat.

---

### 4. Tab Hafalan – Fokus Target & Riwayat

**Tujuan:** Memperlihatkan perkembangan hafalan jangka menengah–panjang.

- Atas:
  - Kartu target aktif:
    - Nama surah.
    - Total ayat.
    - Progres (bar + persentase).
- Tengah:
  - Daftar surah dengan progress ringkas (chip + bar kecil).
  - Indikator surah selesai (ikon centang).
- Bawah:
  - Riwayat setoran hafalan:
    - Tanggal.
    - Surah & ayat.
    - Jenis (Ziyadah/Muroja'ah).
    - Nilai (jika ada).

---

### 5. Tab Tadarus – Progres Bacaan

**Tujuan:** Mengikuti perkembangan bacaan non-setoran.

- Ringkasan:
  - Berapa persen dari target tadarus (mingguan/bulanan).
  - Berapa hari berturut-turut tadarus (streak).
- Detail:
  - Riwayat tadarus (tanggal, surah/ayat).
  - Visual timeline harian (opsional).

---

### 6. Tab Sholat – Pola Ibadah

**Tujuan:** Memahami kebiasaan sholat dalam jangka waktu tertentu.

- Ringkasan:
  - Presentase kedisiplinan sholat.
  - Statistik harian/pekanan (misal: berapa hari penuh 5 waktu).
- Visual:
  - Grafik simple (bar/heatmap kecil) untuk 7 hari terakhir.

---

### 7. Microcopy & Motivasi

- Gunakan bahasa yang:
  - Singkat.
  - Positif.
  - Jelas dampaknya.
- Contoh:
  - Setelah mencatat tadarus:
    - `MasyaAllah, bacaan hari ini tercatat. Terus jaga konsistensimu!`
  - Setelah checklist sholat:
    - `Alhamdulillah, sholat Maghrib hari ini tercatat.`

---

### 8. Prinsip UX Khusus untuk Santri

- **Friction kecil untuk input**:
  - Minimal tap untuk mencatat ibadah.
  - Dialog hanya muncul jika perlu detail tambahan.
- **Reward visual**:
  - Progress bar berwarna hijau yang \"naik\" seiring pencatatan.
  - Badge kecil untuk streak (mis. 7 hari berturut-turut tadarus).
- **Keterbacaan**:
  - Hindari angka terlalu teknis (mis. 0.72); gunakan `72%` + konteks.\n+


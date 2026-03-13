## Solarium Design System – Komponen & Pola Visual

### 1. Card & Surfaces

#### 1.1. SolariumCard

- **Level 1 – Surface Card (tanpa blur)**
  - Digunakan untuk:
    - List item (santri, mentor, setoran).
    - Kartu dalam daftar panjang.
  - Properti:
    - `enableBlur: false`
    - `border`: tipis, warna tergantung tema.
    - `shadows`: ringan (hanya di light mode).

- **Level 2 – Glass Card (blur)**
  - Digunakan untuk:
    - Stat cards di dashboard.
    - Quick Action cards.
    - Hero summary kecil.
  - Properti:
    - `enableBlur: true`
    - `blurSigma`: 12–20.
    - `tintColor`: hijau/putih semi-transparan sesuai tema.

**Aturan:**
- Jangan campur terlalu banyak level dalam satu layar kecil; maksimal 2 level berbeda.
- Card penting selalu punya hierarki lebih kuat (ukuran lebih besar, warna accent lebih jelas).

---

### 2. Chips & Badges

#### 2.1. Status Badge

- Warna standar:
  - **Success:** hijau (`Colors.green` / `accentColor`).
  - **Warning:** amber/oranye.
  - **Error:** merah.
- Bentuk:
  - `borderRadius` 10–20dp.
  - Padding horizontal 8–10dp, vertikal 2–4dp.
- Teks singkat (maks 2 kata) seperti:
  - `Perlu perhatian`
  - `Aktif`
  - `Nonaktif`

#### 2.2. Info Chip

- Dipakai untuk:
  - Menunjukkan metrik kecil (mis. `Nilai: A`).
  - Label filter aktif.

---

### 3. Skeleton & Loading States

- Gunakan pattern skeleton mirip layout final:
  - Jika list berisi avatar + teks → skeleton pakai lingkaran + bar teks.
  - Jika kartu metrik → skeleton kotak dengan height kira-kira sama.
- Perilaku:
  - Tampilkan skeleton:
    - Pada initial load data.
    - Saat filter diganti dengan loading singkat.
  - Jangan tampilkan skeleton dan loading indicator besar sekaligus pada area yang sama; pilih salah satu.

---

### 4. Toast & Snackbar (SolariumToast)

- **SolariumToast** dipakai untuk:
  - Aksi penting yang berhasil/gagal (login, simpan setoran, ekspor PDF).
  - Pesan yang penting tapi tidak blokir UI.
- **Snackbar** bawaan dipakai untuk:
  - Konfirmasi lokal yang ringan (misalnya \"filter direset\").

Aturan copy:
- Maksimal 2 baris teks.
- Selalu sebut subjek + aksi:
  - `Setoran untuk Ahmad berhasil disimpan`
  - `Rapor mentor berhasil diekspor`

---

### 5. Filter Chips & Segmented Controls

- Filter yang sering digunakan:
  - Gunakan `SegmentedButton` (3 opsi atau kurang).
- Filter yang fleksibel/daftar panjang:
  - Gunakan deretan `_FilterChip` horizontal dengan scroll.

Prinsip:
- Label filter harus jelas konteksnya:
  - \"Periode: 7 hari\" lebih jelas dibanding label tunggal \"7 hari\" tanpa judul kelompok.

---

### 6. Icons & Ilustrasi

- Gunakan ikon Material yang:
  - Semantik (mosque, people, star).
  - Konsisten di semua role untuk konsep yang sama.
- Hindari ikon berbeda untuk arti yang sama di tempat berbeda.


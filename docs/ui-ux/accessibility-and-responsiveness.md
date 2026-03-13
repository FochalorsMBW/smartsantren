## Aksesibilitas & Responsiveness Guidelines

### 1. Kontras & Warna

- Gunakan kombinasi warna yang memenuhi minimal kontras:
  - Teks utama vs background: ≥ 4.5:1.
  - Teks besar (≥18pt) vs background: ≥ 3:1.
- Prinsip penggunaan warna:
  - Jangan gunakan warna saja untuk membedakan status (tambahkan ikon/badge).
  - Di dark mode, hindari putih murni di atas background gelap + blur; gunakan `Colors.white` dengan alpha ~0.7.

### 2. Tipografi

- Gunakan Plus Jakarta Sans di seluruh aplikasi.
- Ukuran minimal:
  - Label sekunder/description: 12–13 pt.
  - Body teks: 14–16 pt.
  - Heading kecil (section title): 16–18 pt, bold.
  - Angka utama di stat card: 24–32 pt.

### 3. Target Sentuh & Spacing

- Semua elemen yang bisa di-tap:
  - Tinggi minimal: 44dp.
  - Jarak antar elemen tap: minimal 8dp.
- Tombol ikon penting (misalnya input setoran) diberi:
  - Area tap yang cukup besar (padding).
  - Label teks di dekatnya atau tooltip di desktop.

### 4. Responsiveness (Mobile vs Desktop)

- **Mobile:**
  - Navigation utama via Drawer/AppBar.
  - Sections disusun vertikal dengan prioritas: Hero → Quick Actions → List.
  - Grid dikurangi column-nya (contoh mentor grid 2 kolom).

- **Desktop:**
  - Sidebar tetap di kiri untuk Admin/Mentor.
  - Layout menggunakan kombinasi grid (Row + Expanded) untuk stat & quick actions.
  - Manfaatkan ruang horizontal untuk menampilkan lebih banyak informasi tanpa scroll berlebih.

### 5. Keyboard & Focus (Web/Desktop)

- Pastikan komponen form & tombol dapat diakses via keyboard:
  - Tab order logis (atas ke bawah, kiri ke kanan).
  - Fokus terlihat jelas (outline atau perubahan warna border).


---
name: Lengkapi Fitur SmartSantren
overview: Rencana bertahap untuk melengkapi navigasi ke Profile dan logout, data santri dan persist dialog, notifikasi dan pengaturan, grafik rekapitulasi, logo PDF, serta penanganan 401 dan checkLoggedInStatus.
todos: []
isProject: false
---

# Rencana: Kembangkan Fitur dan Lengkapi SmartSantren

## Konteks

Setelah refactor Manajemen Santri/Mentor dan Dashboard Mentor, masih ada gap: Profile tidak terjangkau dari dashboard, logout dari Profile belum memanggil AuthCubit, menu Profil/Settings di Admin dan Mentor kosong, Santri pakai data mock dan dialog tidak persist, notifikasi belum dipakai, Rekapitulasi masih placeholder, PDF tanpa logo, dan 401/checkLoggedInStatus belum diimplementasi.

---

## Phase 1: Navigasi ke Profile dan Logout

**Tujuan:** Semua role bisa membuka halaman Profile dan logout dari sana; menu Profil/Pengaturan di Admin dan Mentor mengarah ke halaman yang benar.

- **Profile page – data dinamis dan logout**
  - Di [profile_settings_page.dart](smartsantren/lib/features/profile/presentation/pages/profile_settings_page.dart): Ambil nama, email, dan role dari `context.read<AuthCubit>()` (state `Authenticated.user`) dan tampilkan di header serta kartu "Informasi Akun". Ganti teks hardcoded (Ahmad Syafiq, santri@..., Santri).
  - Di `_confirmLogout`: Panggil `context.read<AuthCubit>().logout()`, tutup dialog, dan hilangkan SnackBar (opsional: gunakan SolariumToast sekali saja untuk umpan balik).
- **Admin dashboard – aksi menu avatar**
  - Di [admin_dashboard_page.dart](smartsantren/lib/features/admin/presentation/pages/admin_dashboard_page.dart) `onSelected` PopupMenuButton (sekitar baris 799): Untuk `value == 'profile'` → `Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileSettingsPage()))`. Untuk `value == 'settings'` → navigasi ke konten Pengaturan di dalam halaman yang sama (mis. set state `_selectedMenu` ke key yang menampilkan `_buildSettingsSlivers` / section Pengaturan), atau push ke halaman Profile (karena Profile sudah berisi pengaturan). Pilih salah satu: "Profil" dan "Pengaturan" sama-sama ke ProfileSettingsPage, atau "Pengaturan" tetap di Admin (scroll ke section Settings).
- **Mentor dashboard – aksi menu avatar**
  - Di [mentor_dashboard_page.dart](smartsantren/lib/features/mentor/presentation/pages/mentor_dashboard_page.dart) `onSelected` (sekitar baris 246): Untuk `value == 'profile'` dan `value == 'settings'` → `Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileSettingsPage()))` (satu halaman untuk profil dan pengaturan).
- **Santri dashboard – drawer ke Profile dan Logout**
  - Di [santri_dashboard_page.dart](smartsantren/lib/features/santri/presentation/pages/santri_dashboard_page.dart): Tambah ListTile "Profil" (leading: Icons.person_outline) yang `onTap` → tutup drawer lalu `Navigator.push(ProfileSettingsPage)`. Tambah ListTile "Log Out" (leading: Icons.logout, warna merah) yang `onTap` → tampilkan `LogoutConfirmationDialog` dan `onConfirm` panggil `context.read<AuthCubit>().logout()`. Pastikan drawer tidak memakai `const ListTile` agar onTap jalan.

**Hasil:** Profil bisa diakses dari Admin/Mentor/Santri; logout dari Profile dan dari Santri drawer memanggil AuthCubit; menu Profil/Pengaturan tidak lagi no-op.

---

## Phase 2: Santri – Data Nyata dan Persist Dialog

**Tujuan:** Dashboard santri tidak hanya mengandalkan satu `_mockSantri` statis; input Tadarus/Sholat dari dialog tersimpan (minimal in-memory) dan tampil di dashboard.

- **State dan sumber data**
  - Perkenalkan state holder untuk data santri yang sedang login: mis. **SantriCubit** (state: `SantriModel?`, loading/error). Load awal: dari repository (mis. `SantriRepository.getMyProgress()` atau dari `MockSantriDataSource.getSantriById(userId)`). Untuk sekarang tetap pakai mock: saat init, set santri dari mock (atau dari repo jika interface sudah ada). Santri dashboard dan dialog harus bisa mengakses cubit ini (BlocProvider di atas dashboard, atau di main untuk role santri).
  - Alternatif minimal tanpa cubit: naikkan state `SantriModel` ke StatefulWidget dashboard; dialog menerima callback `void Function(SantriModel updated)` dan saat simpan panggil callback lalu `Navigator.pop`. Untuk "lengkapi" yang konsisten dengan mentor/admin (pakai cubit), disarankan pakai **SantriCubit**.
- **SantriCubit dan repository**
  - Buat `SantriCubit` (load santri by user id atau mock), dan `updateProgress` / `addSetoranLog` / `updateSholat` dll. sesuai kebutuhan dialog. Repository: bisa pakai `SantriRepositoryImpl` + `MockSantriDataSource` dengan method mis. `getSantriByUserId(String)` yang return satu santri (mock). Register BlocProvider di `main.dart` untuk role santri (atau provider di level route santri).
  - Dashboard: ganti `_mockSantri` dengan `context.watch<SantriCubit>().state` (atau BlocBuilder); tampilkan loading/error jika perlu.
- **Dialog Tadarus dan Sholat**
  - [santri_tadarus_dialog.dart](smartsantren/lib/features/santri/presentation/widgets/santri_tadarus_dialog.dart) dan [santri_sholat_dialog.dart](smartsantren/lib/features/santri/presentation/widgets/santri_sholat_dialog.dart): Saat simpan, panggil cubit (atau callback) untuk update progress/history (tambah SetoranLog, update sholat, dll.) lalu `Navigator.pop` dan beri umpan balik (toast/haptic opsional).

**Hasil:** Santri dashboard menampilkan data dari satu sumber (cubit/repo); input dari dialog mengubah state dan terlihat di dashboard.

---

## Phase 3: Notifikasi dan Pengaturan

**Tujuan:** Tombol notifikasi dipakai di dashboard; tindakan "Tandai sudah dibaca" berfungsi; tile Pengaturan/Profil Pondok punya aksi nyata.

- **NotificationButton di layout**
  - Tambahkan **NotificationButton** di AppBar (actions) pada [admin_dashboard_page.dart](smartsantren/lib/features/admin/presentation/pages/admin_dashboard_page.dart) dan [mentor_dashboard_page.dart](smartsantren/lib/features/mentor/presentation/pages/mentor_dashboard_page.dart) (dan opsional [santri_dashboard_page.dart](smartsantren/lib/features/santri/presentation/pages/santri_dashboard_page.dart)). Letakkan di samping avatar/menu (mis. sebelum PopupMenuButton).
- **NotificationPanel – state dan aksi**
  - Ubah **NotificationPanel** agar menerima data notifikasi dan callback (atau pakai **NotificationCubit**): daftar item dengan flag `isRead`. "Tandai sudah dibaca" → panggil `markAllRead()` (update state). "Lihat Semua" → bisa `Navigator.push` ke halaman Daftar Notifikasi penuh atau sekadar tutup panel; untuk lengkapi minimal, tutup panel dan optional navigasi ke route kosong/placeholder.
  - Jika pakai cubit: NotificationCubit (state: list notifikasi mock), NotificationButton/Panel pakai BlocProvider di scope yang sesuai (mis. di dalam masing-masing dashboard).
- **Admin – Profil Pondok dan tile kosong**
  - Di [admin_dashboard_page.dart](smartsantren/lib/features/admin/presentation/pages/admin_dashboard_page.dart), untuk `_buildSettingsTile` under "Profil Pondok" (Nama Pondok, Alamat, dll.): ganti `onTap: () {}` dengan aksi nyata: mis. tampilkan dialog edit (TextField) yang menyimpan ke state lokal/cubit (AdminPondokCubit atau variabel di AdminCubit), atau push ke halaman edit sederhana. Cukup satu contoh (mis. "Nama Pondok") yang benar-benar mengubah state dan tampilan; sisanya bisa pola sama.

**Hasil:** Notifikasi terlihat dan "Tandai sudah dibaca" berfungsi; setidaknya satu tile Profil Pondok bisa diedit dan tersimpan.

---

## Phase 4: Rekapitulasi Grafik, Logo PDF, dan 401

**Tujuan:** Rekapitulasi menampilkan grafik nyata; PDF memakai logo; saat API mengembalikan 401, logout otomatis; checkLoggedInStatus tidak lagi UnimplementedError.

- **Rekapitulasi – grafik**
  - Di [admin_dashboard_page.dart](smartsantren/lib/features/admin/presentation/pages/admin_dashboard_page.dart) `_buildRekapitulasiSlivers`, ganti Container placeholder "Visualisasi Grafik sedang disiapkan" dengan grafik **fl_chart** (sudah dipakai di santri). Gunakan data dari `state.santris` (atau mock series): mis. BarChart/LineChart untuk "Efisiensi Hafalan" dan "Kehadiran Sholat" per minggu/bulan. Sumber data: hitung dari `santris` + history setoran/sholat jika ada, atau mock list `BarChartGroupData` / `FlSpot` untuk demo.
- **PDF – logo**
  - Siapkan aset logo (mis. `assets/images/logo.png`) dan daftarkan di [pubspec.yaml](smartsantren/pubspec.yaml). Di [pdf_generator.dart](smartsantren/lib/core/utils/pdf_generator.dart), ganti `pw.Placeholder()` di header dengan `pw.Image` dari asset (mis. pakai `rootBundle.load('assets/images/logo.png')` lalu `pw.MemoryImage(bytes)`) di `generateAdminReport` dan `generateMentorReport` (atau helper bersama).
- **401 – logout otomatis**
  - [api_client.dart](smartsantren/lib/core/network/api_client.dart) saat ini di `onError` hanya komentar "Dispatch event logout". Tambah parameter opsional `void Function()? onUnauthorized` ke constructor ApiClient; saat `e.response?.statusCode == 401`, panggil `onUnauthorized?.call()`. Di tempat ApiClient dibuat (mis. service locator atau factory), inject callback yang memanggil logout (contoh: simpan referensi ke AuthCubit atau gunakan navigator key + context untuk `read<AuthCubit>().logout()`). Karena saat ini AuthRepositoryImpl mungkin belum memakai ApiClient, langkah ini mempersiapkan mekanisme untuk nanti.
- **checkLoggedInStatus**
  - Di [auth_repository_impl.dart](smartsantren/lib/features/auth/data/repositories/auth_repository_impl.dart), implementasikan `checkLoggedInStatus`: baca token dari SecureStorageService; jika tidak ada, return `Left(Exception(...))`. Jika ada, baca juga data user yang di-cache (nama, email, role) dari secure storage; jika tersedia, return `Right(User(...))`. Ini mengharuskan saat login berhasil kita menyimpan cache user (nama, email, role) ke secure storage. Perluas [SecureStorageService](smartsantren/lib/core/services/secure_storage_service.dart) dengan metode seperti `saveUserCache`/`getUserCache` (format bebas, mis. JSON). Di `AuthRepositoryImpl.login`, setelah dapat User, panggil `secureStorage.saveUserCache(...)`; di `checkLoggedInStatus` baca token + user cache dan return Right(user) atau Left.

**Hasil:** Rekapitulasi menampilkan grafik; PDF memakai logo; 401 memicu logout bila callback di-set; session bisa di-restore dari cache (tanpa UnimplementedError).

---

## Urutan dan Ketergantungan

```mermaid
flowchart LR
  P1[Phase 1: Profile dan Logout]
  P2[Phase 2: Santri Data]
  P3[Phase 3: Notifikasi dan Settings]
  P4[Phase 4: Grafik, PDF, 401, Session]
  P1 --> P2
  P1 --> P3
  P2 --> P4
  P3 --> P4
```



- Phase 1 tidak bergantung pada phase lain dan sebaiknya duluan (navigasi dan logout dasar).
- Phase 2 dan 3 bisa paralel setelah Phase 1.
- Phase 4 bisa dilakukan terakhir (grafik, aset, dan infrastruktur auth/API).

---

## File Kunci


| Area               | File                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| ------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Profile & logout   | [profile_settings_page.dart](smartsantren/lib/features/profile/presentation/pages/profile_settings_page.dart), [admin_dashboard_page.dart](smartsantren/lib/features/admin/presentation/pages/admin_dashboard_page.dart), [mentor_dashboard_page.dart](smartsantren/lib/features/mentor/presentation/pages/mentor_dashboard_page.dart), [santri_dashboard_page.dart](smartsantren/lib/features/santri/presentation/pages/santri_dashboard_page.dart) |
| Auth               | [auth_cubit.dart](smartsantren/lib/features/auth/presentation/cubit/auth_cubit.dart), [auth_repository_impl.dart](smartsantren/lib/features/auth/data/repositories/auth_repository_impl.dart), [secure_storage_service.dart](smartsantren/lib/core/services/secure_storage_service.dart)                                                                                                                                                             |
| Santri state       | SantriCubit (baru), [santri_dashboard_page.dart](smartsantren/lib/features/santri/presentation/pages/santri_dashboard_page.dart), [santri_tadarus_dialog.dart](smartsantren/lib/features/santri/presentation/widgets/santri_tadarus_dialog.dart), [santri_sholat_dialog.dart](smartsantren/lib/features/santri/presentation/widgets/santri_sholat_dialog.dart)                                                                                       |
| Notifikasi         | [notification_button.dart](smartsantren/lib/features/notifications/presentation/widgets/notification_button.dart), [notification_panel.dart](smartsantren/lib/features/notifications/presentation/widgets/notification_panel.dart)                                                                                                                                                                                                                   |
| Admin settings     | [admin_dashboard_page.dart](smartsantren/lib/features/admin/presentation/pages/admin_dashboard_page.dart) `_buildSettingsSlivers` / Profil Pondok                                                                                                                                                                                                                                                                                                    |
| Rekapitulasi & PDF | [admin_dashboard_page.dart](smartsantren/lib/features/admin/presentation/pages/admin_dashboard_page.dart) `_buildRekapitulasiSlivers`, [pdf_generator.dart](smartsantren/lib/core/utils/pdf_generator.dart)                                                                                                                                                                                                                                          |
| API / 401          | [api_client.dart](smartsantren/lib/core/network/api_client.dart)                                                                                                                                                                                                                                                                                                                                                                                     |


---

## Ringkasan Todo

- Phase 1: Profile dinamis + logout dari Profile; navigasi Profil/Settings di Admin & Mentor; drawer Santri (Profil + Logout).
- Phase 2: SantriCubit + repo/mock; dashboard pakai state cubit; dialog Tadarus/Sholat memanggil update dan persist in-memory.
- Phase 3: NotificationButton di AppBar Admin/Mentor (dan opsional Santri); state/cubit notifikasi + "Tandai sudah dibaca"; tile Profil Pondok (minimal satu) bisa edit dan simpan.
- Phase 4: Grafik fl_chart di Rekapitulasi; logo PDF dari asset; ApiClient 401 callback; implementasi checkLoggedInStatus + cache user di secure storage.


# Rancangan Struktur Folder SmartSantren (Clean Architecture)

Aplikasi ini menggunakan pendekatan **Feature-First Clean Architecture**, yang memisahkan setiap fitur utama (seperti Auth, Admin, Mentor, Santri) ke dalam modul tersendiri. Setiap fitur memiliki layer `data`, `domain`, dan `presentation`.

```text
lib/
├── core/                       # Kode inti yang digunakan lintas fitur
│   ├── constants/              # Tema, warna (Deep Green), endpoint API
│   │   ├── colors.dart
│   │   ├── endpoints.dart
│   │   └── text_styles.dart
│   ├── error/                  # Exception dan Failure handling
│   │   ├── exceptions.dart
│   │   └── failures.dart
│   ├── network/                # Konfigurasi Dio / HTTP client
│   │   └── api_client.dart
│   ├── security/               # Implementasi keamanan
│   │   ├── biometric_auth.dart # FaceID/Fingerprint util
│   │   ├── encryption.dart     # Enkripsi lokal (Secure Storage)
│   │   └── jwt_interceptor.dart# Bearer Token handling
│   └── usecase/                # Base UseCase class
│       └── usecase.dart
├── features/                   # Fitur-fitur utama aplikasi
│   ├── auth/                   # Modul Autentikasi (Multi-Role)
│   │   ├── data/
│   │   │   ├── datasources/    # Remote & Local Auth Datasource
│   │   │   ├── models/         # User Model (DTO)
│   │   │   └── repositories/   # AuthRepositoryImpl
│   │   ├── domain/
│   │   │   ├── entities/       # User Entity (termasuk Role: Admin/Mentor/Santri)
│   │   │   ├── repositories/   # AuthRepository interface
│   │   │   └── usecases/       # Login, Logout, BiometricLogin UseCases
│   │   └── presentation/       # UI Login & Auth Cubit
│   │       ├── cubit/
│   │       └── pages/
│   ├── admin/                  # Modul Admin
│   │   ├── data/
│   │   ├── domain/             # UseCase: CRUD Santri/Mentor, Export Laporan
│   │   └── presentation/       # UI khusus Admin (Tablet/Web Response)
│   ├── mentor/                 # Modul Mentor
│   │   ├── data/
│   │   ├── domain/             # UseCase: Input Setoran, Beri Nilai, Set Target
│   │   └── presentation/       # Dashboard Mentor UI, List Santri Lazy Loading
│   └── santri/                 # Modul Santri
│       ├── data/
│       ├── domain/             # UseCase: Lihat Target, Riwayat, Nilai, Progress
│       └── presentation/       # Dashboard Santri, Chart Progress Interaktif
└── main.dart                   # Entry point aplikasi & Dependency Injection
```

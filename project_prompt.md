# SmartSantren Project Prompt & Context

## 1. Project Overview
**SmartSantren** is a modern, real-time operational management platform for Islamic Boarding Schools (Pesantren). The mission is to digitize and streamline the monitoring of students' (Santri) progress in religious activities, academic performance, and daily discipline.

- **Primary Goal**: Facilitate transparent and efficient data flow between Santri, Mentors (Ustadz/Ustadzah), and Administrators.
- **Key Focus**: Real-time monitoring of Al-Qur'an memorization (Hafalan), daily worship (Ibadah), and administrative reporting.

---

## 2. Technical Stack
- **Framework**: [Flutter](https://flutter.dev) (Multi-platform: Android, iOS, Windows, Web).
- **Language**: [Dart](https://dart.dev).
- **State Management**: [Flutter BLoC / Cubit](https://pub.dev/packages/flutter_bloc).
- **Backend/Database**: [Firebase](https://firebase.google.com) (Authentication, Cloud Firestore).
- **Design System**: Solarium (Custom Material 3 base).
- **Typography**: Plus Jakarta Sans (via Google Fonts).
- **Key Dependencies**: 
  - `firebase_core`, `cloud_firestore`, `firebase_auth`
  - `skeletonizer` (for Shimmer loading)
  - `pdf` & `printing` (for report generation)
  - `google_fonts`

---

## 3. Architecture: Feature-First Clean Architecture
The project follows a **Feature-First Clean Architecture** pattern, ensuring high scalability and maintainability by isolating concerns into three distinct layers:

### Layer Structure (per Feature):
1.  **Data Layer**:
    - `datasources`: Remote (Firestore) and Local (Secure Storage) data fetching.
    - `models`: Data Transfer Objects (DTOs) with JSON serialization.
    - `repositories`: Implementation of domain repositories.
2.  **Domain Layer**:
    - `entities`: Plain Dart objects representing the business logic.
    - `repositories`: Abstract interfaces for data operations.
    - `usecases`: Specific business rules (e.g., `InputHafalanUseCase`, `LoginUseCase`).
3.  **Presentation Layer**:
    - `cubit/bloc`: Logic for UI state management.
    - `pages`: Main screens/views.
    - `widgets`: Feature-specific UI components.

### Core Directory:
- `lib/core`: Shared infrastructure code.
  - `theme/`: Solarium design system definitions.
  - `widgets/`: Global reusable components (e.g., `SolariumCard`, `SolariumButton`).
  - `access/`: Role-based access control (RBAC) logic.

---

## 4. Solarium Design System (Aesthetics)
The "Solarium" design system is inspired by the concept of a **"Glass room filled with warm light"**, prioritizing a premium, modern, and serene atmosphere.

### Visual Principles:
- **Glassmorphism**: Extensive use of frosted glass effects (`BackdropFilter` with blur).
- **Gooey Effects**: Fluid UI transitions, especially in navigation (e.g., `GooeyBottomNav`).
- **Warm Lighting**: Ambient tints using Gold, Amber, and Cream colors.
- **Responsive Layout**: Adapts seamlessly to Mobile, Tablet, and Windows Desktop.

### Color Palette:
- **Primary**: Deep Green (`#1B5E20`) & Solar Green (`#2E7D32`).
- **Accents**: Warm Amber (`#F59E0B`), Gold, and Mint White.
- **Surface**: Soft Sand (`#FDFCFB`) for Light Mode, Charcoal (`#1C1917`) for Dark Mode.

---

## 5. Core Features & Roles

### A. Santri (Student) Role
- **Hafalan Tracker**: Progress bar and per-surah tracking for Al-Qur'an memorization.
- **Worship Checklist**: Daily logging of Sholat 5 waktu and Sunnah.
- **Tadarus Log**: Monitoring Quran reading progress with "Khatam" targets.
- **Interactive Charts**: Visual representation of spiritual growth.

### B. Mentor (Ustadz/Ustadzah) Role
- **Guided Management**: List of assigned Santri with quick-access status.
- **Quick Input**: Optimized forms for recording memorization during face-to-face sessions.
- **Discipline Monitoring**: Overview of spiritual consistency for all assigned students.
- **PDF Reports**: One-click generation of student progress reports for parents.

### C. Administrator Role
- **Centralized Management**: Full CRUD operations for Santri, Mentors, and classes.
- **Smart Plotting**: Tool to assign Santri to specific Mentors efficiently.
- **Security & RBAC**: Manage permissions and role-based access.
- **Global Analytics**: Dashboard showing the overall progress of the entire Pesantren.

---

## 6. Key UI Components
- **SolariumCard**: The primary building block; a frosted glass container with iOS-style aesthetics and optional "liquid" gradients.
- **GooeyBottomNav**: A dynamic, fluid navigation bar for mobile transitions.
- **SolariumThemeReveal**: Smooth transitions between Light and Dark modes.
- **SolariumSkeleton**: Custom shimmering loaders (using Skeletonizer) for data-heavy views.

---

## 7. Development Guidelines
- **Strict Clean Architecture**: Never put business logic in the UI; always use Cubits.
- **Dependency Injection**: Use `get_it` or manual constructor injection via a central locator.
- **Error Handling**: Use the `Either<Failure, T>` pattern from the `fpdart` or similar approach for functional error handling.
- **UI First**: All new components must adhere to the Solarium design system tokens (colors, spacing, typography).

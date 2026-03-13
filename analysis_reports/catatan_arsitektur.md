# Catatan Arsitektur UI Kompleks dengan Flutter

## (BLoC & Riverpod Compatible Architecture)

Dokumen ini merangkum pola arsitektur, struktur kode, dan prinsip desain
untuk menangani UI kompleks menggunakan:

-   Flutter + BLoC
-   Flutter + Riverpod (StateNotifier / Notifier / AsyncNotifier)

Dokumen ini tidak bergantung pada state management tertentu sehingga
dapat digunakan sebagai pedoman arsitektur jangka panjang.

------------------------------------------------------------------------

# 1. Prinsip Utama Arsitektur

## 1.1 Separation of Concerns

  Layer                             Tanggung Jawab
  --------------------------------- ----------------------------------
  UI / Widget                       Render state & kirim intent
  State Manager (Bloc / Notifier)   Orkestrasi state & business rule
  Domain / Entity                   Representasi konsep bisnis
  Repository                        Abstraksi akses data
  DataSource                        API / DB / MQTT / Storage

UI tidak boleh: - Menentukan query API\
- Menyimpan business rule\
- Mengakses DataSource langsung\
- Membuat Entity dari JSON

------------------------------------------------------------------------

# 2. Context-Driven UI

## 2.1 Role ≠ Context

-   Role → siapa user\
-   Context → dari mana halaman dibuka

Keduanya tidak boleh dicampur.

------------------------------------------------------------------------

# 3. FeatureContext Pattern

``` dart
sealed class FeatureContext {
  const FeatureContext();

  bool get allowRoleSwitch;
  bool get allowMultiTypeData;
}
```

Contoh implementasi:

``` dart
class RoleContext extends FeatureContext {
  const RoleContext();

  @override
  bool get allowRoleSwitch => true;

  @override
  bool get allowMultiTypeData => true;
}
```

``` dart
class LocationContext extends FeatureContext {
  final String locationId;

  const LocationContext(this.locationId);

  @override
  bool get allowRoleSwitch => false;

  @override
  bool get allowMultiTypeData => true;
}
```

------------------------------------------------------------------------

# 4. State Design

State harus: - Immutable - Deskriptif (menyimpan fakta, bukan hasil
logika UI) - Tidak menyimpan flag presentational

``` dart
class FeatureState {
  final FeatureContext context;
  final List<EntityA> primaryData;
  final PageMeta primaryPage;
  final bool isLoadingInitial;

  const FeatureState({
    required this.context,
    this.primaryData = const [],
    this.primaryPage = const PageMeta(),
    this.isLoadingInitial = false,
  });

  FeatureState copyWith({
    FeatureContext? context,
    List<EntityA>? primaryData,
    PageMeta? primaryPage,
    bool? isLoadingInitial,
  }) {
    return FeatureState(
      context: context ?? this.context,
      primaryData: primaryData ?? this.primaryData,
      primaryPage: primaryPage ?? this.primaryPage,
      isLoadingInitial: isLoadingInitial ?? this.isLoadingInitial,
    );
  }
}
```

------------------------------------------------------------------------

# 5. Derived State

Gunakan derived state jika: - Bisa dihitung dari state utama - Tidak
mempengaruhi API - Tidak perlu persistence

``` dart
extension FeatureStateX on FeatureState {
  bool get canLoadMore =>
      primaryPage.page < primaryPage.totalPage;

  bool get shouldShowRoleSwitch =>
      context.allowRoleSwitch;
}
```

------------------------------------------------------------------------

# 6. Query Builder (State Manager Responsibility)

``` dart
Map<String, String> buildQuery(
  FeatureContext context,
  UserRole activeRole,
) {
  return switch (context) {
    RoleContext() => activeRole.toQuery(),
    LocationContext(:final locationId) => {
      'location_id': locationId,
    },
  };
}
```

Hanya State Manager yang tahu query API.

------------------------------------------------------------------------

# 7. Implementasi Dengan BLoC

``` dart
class FeatureBloc extends Bloc<FeatureEvent, FeatureState> {
  final FeatureRepository repository;

  FeatureBloc(this.repository)
      : super(const FeatureState(context: RoleContext())) {

    on<OpenWithContext>((event, emit) async {
      emit(state.copyWith(
        context: event.context,
        isLoadingInitial: true,
      ));

      final result = await repository.fetchData();
      emit(state.copyWith(
        primaryData: result,
        isLoadingInitial: false,
      ));
    });
  }
}
```

------------------------------------------------------------------------

# 8. Implementasi Dengan Riverpod

``` dart
class FeatureNotifier extends StateNotifier<FeatureState> {
  final FeatureRepository repository;

  FeatureNotifier(this.repository)
      : super(const FeatureState(context: RoleContext()));

  Future<void> openWithContext(FeatureContext context) async {
    state = state.copyWith(
      context: context,
      isLoadingInitial: true,
    );

    final result = await repository.fetchData();

    state = state.copyWith(
      primaryData: result,
      isLoadingInitial: false,
    );
  }
}
```

------------------------------------------------------------------------

# 9. MQTT / Stream Integration

Repository menjadi aggregator berbagai sumber data.

BLoC dan Riverpod sama-sama harus: - Subscribe di state manager -
Cleanup subscription - Update state secara immutable

------------------------------------------------------------------------

# 10. UI Code Organization

## 10.1 Derived Calculations

Perhitungan yang berasal dari data entity **HARUS** diletakkan di extension
method pada entity, BUKAN di widget.

``` dart
// ❌ SALAH: Perhitungan di widget
Widget _buildSummaryCard(SiswaJenjangEntity data) {
  final percentage = data.summary.grandTotalSiswa > 0
      ? (data.summary.grandTotalShalat / data.summary.grandTotalSiswa * 100)
      : 0.0;
  // ...
}

// ✅ BENAR: Extension pada entity
extension SiswaJenjangSummaryX on SiswaJenjangSummaryEntity {
  double get shalatPercentage =>
      grandTotalSiswa > 0 ? (grandTotalShalat / grandTotalSiswa * 100) : 0.0;
}

// Di widget:
Widget _buildSummaryCard(SiswaJenjangEntity data) {
  final percentage = data.summary.shalatPercentage;
  // ...
}
```

## 10.2 Helper Functions

Helper functions (formatting, parsing, dll) **HARUS** diletakkan di
`lib/core/utils/`, BUKAN di file screen.

``` dart
// ❌ SALAH: Helper function di file screen
// statistik_siswa_screen.dart
String formatTanggalIndonesia(DateTime date) {
  return DateFormat("d MMMM y", "id_ID").format(date);
}

String getMonthName(int month) {
  const months = ['Januari', 'Februari', ...];
  return months[month - 1];
}

// ✅ BENAR: Helper function di core/utils
// lib/core/utils/date_formatter.dart
class DateFormatter {
  static String formatIndonesia(DateTime date) {
    return DateFormat("d MMMM y", "id_ID").format(date);
  }

  static String getMonthName(int month) {
    const months = ['Januari', 'Februari', ...];
    return months[month - 1];
  }
}
```

## 10.3 Utility Methods

Utility methods untuk parsing dan formatting **HARUS** diletakkan di
`lib/core/utils/`, BUKAN sebagai private method di widget.

``` dart
// ❌ SALAH: Utility method di widget
class _StatistikSiswaScreenState extends ConsumerState<...> {
  Color _parseColor(String hexColor) {
    return Color(int.parse(hexColor.replaceFirst('#', '0xFF')));
  }

  String _formatNumber(int number) {
    if (number >= 1000000) return '${(number / 1000000).toStringAsFixed(1)}M';
    if (number >= 1000) return '${(number / 1000).toStringAsFixed(1)}K';
    return number.toString();
  }
}

// ✅ BENAR: Utility di core/utils
// lib/core/utils/color_utils.dart
class ColorUtils {
  static Color fromHex(String hexColor) {
    return Color(int.parse(hexColor.replaceFirst('#', '0xFF')));
  }
}

// lib/core/utils/number_formatter.dart
class NumberFormatter {
  static String compact(int number) {
    if (number >= 1000000) return '${(number / 1000000).toStringAsFixed(1)}M';
    if (number >= 1000) return '${(number / 1000).toStringAsFixed(1)}K';
    return number.toString();
  }
}
```

## 10.4 Enum Display Text

Display text untuk enum **HARUS** diletakkan di extension pada enum tersebut,
BUKAN sebagai method di widget.

``` dart
// ❌ SALAH: Logic di widget
String _getPeriodDisplayText() {
  switch (_selectedPeriod) {
    case SiswaJenjangPeriod.today:
      return formatTanggalIndonesia(currentDate);
    case SiswaJenjangPeriod.week:
      return '${formatTanggalIndonesia(startOfWeek)} - ${formatTanggalIndonesia(endOfWeek)}';
    case SiswaJenjangPeriod.month:
      return '${getMonthName(currentDate.month)} ${currentDate.year}';
  }
}

// ✅ BENAR: Extension pada enum
extension SiswaJenjangPeriodX on SiswaJenjangPeriod {
  String displayText(DateTime baseDate) {
    return switch (this) {
      SiswaJenjangPeriod.today => DateFormatter.formatIndonesia(baseDate),
      SiswaJenjangPeriod.week => _formatWeekRange(baseDate),
      SiswaJenjangPeriod.month => _formatMonthYear(baseDate),
    };
  }

  String _formatWeekRange(DateTime date) { ... }
  String _formatMonthYear(DateTime date) { ... }
}
```

## 10.5 Struktur Folder Utils

```
lib/core/utils/
├── date_formatter.dart      # Formatting tanggal
├── number_formatter.dart    # Formatting angka
├── color_utils.dart         # Utility warna
├── string_utils.dart        # Utility string
└── log.dart                 # Logging utility
```

------------------------------------------------------------------------

# 11. Anti-Pattern

❌ API call di Widget\
❌ StreamBuilder langsung ke MQTT\
❌ Repository diakses langsung dari UI\
❌ Role logic di Widget\
❌ Entity dibuat dari JSON di UI\
❌ Perhitungan derived di Widget\
❌ Helper function di file screen\
❌ Utility method sebagai private method di widget\
❌ Display text logic di widget (seharusnya di extension enum/entity)

------------------------------------------------------------------------

# 12. Mental Model Final

Role = siapa user\
Context = dari mana halaman dibuka\
State Manager = orkestrator\
Repository = abstraksi data\
State = snapshot fakta\
UI = renderer

------------------------------------------------------------------------

Dokumen ini direkomendasikan sebagai pedoman internal tim untuk
pengembangan aplikasi Flutter skala menengah hingga besar.

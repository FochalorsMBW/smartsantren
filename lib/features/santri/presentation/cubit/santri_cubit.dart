import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../mentor/data/models/santri_model.dart';
import 'santri_dashboard_state.dart';

/// Cubit managing the logged-in santri's own data.
/// Holds a [SantriModel] in memory and exposes mutators so that
/// dashboard dialogs can persist changes without losing state.
class SantriCubit extends Cubit<SantriDashboardState> {
  SantriCubit() : super(SantriDashboardInitial());

  /// Load initial mock data for the logged-in santri.
  void loadSantri({String? userId}) {
    emit(SantriDashboardLoading());

    // Mock data — replace with a repository call later
    final mock = SantriModel(
      id: userId ?? 'S001',
      name: 'Ahmad Syafiq',
      progressList: [
        SurahProgress(surahName: "An-Naba'", completedAyahs: 10),
        SurahProgress(surahName: "An-Nazi'at", completedAyahs: 46),
      ],
      history: [
        SetoranLog(
          surahName: "An-Naba'",
          startAyat: 1,
          endAyat: 10,
          date: DateTime.now().subtract(const Duration(days: 1)),
          assessment: {'tajwid': 90, 'lancar': 95, 'fasohah': 90},
        ),
        SetoranLog(
          surahName: "An-Nazi'at",
          startAyat: 1,
          endAyat: 25,
          date: DateTime.now().subtract(const Duration(days: 3)),
          assessment: {'tajwid': 80, 'lancar': 85, 'fasohah': 80},
        ),
        SetoranLog(
          surahName: "An-Nazi'at",
          startAyat: 26,
          endAyat: 46,
          date: DateTime.now().subtract(const Duration(days: 5)),
          assessment: {'tajwid': 85, 'lancar': 80, 'fasohah': 85},
        ),
      ],
      photoUrl: 'https://ui-avatars.com/api/?name=Ahmad+Syafiq',
    );

    emit(SantriDashboardLoaded(mock));
  }

  // ── Mutators ────────────────────────────────────────────────────────────

  /// Add a tadarus log produced by the tadarus dialog.
  void addTadarusLog(TadarusLog log) {
    final current = state;
    if (current is! SantriDashboardLoaded) return;

    final santri = current.santri;
    final updated = SantriModel(
      id: santri.id,
      name: santri.name,
      progressList: santri.progressList,
      history: santri.history,
      photoUrl: santri.photoUrl,
      tadarusHistory: [...santri.tadarusHistory, log],
      sholatRecords: santri.sholatRecords,
    );
    emit(SantriDashboardLoaded(updated));
  }

  /// Record sunnah sholat results from the sholat dialog.
  void addSholatRecord(Map<String, bool> sunnahResults) {
    final current = state;
    if (current is! SantriDashboardLoaded) return;

    final santri = current.santri;
    final record = SholatRecord(
      date: DateTime.now(),
      isSubuh: true,
      isDzuhur: true,
      isAshar: false,
      isMaghrib: false,
      isIsya: false,
    );

    final updated = SantriModel(
      id: santri.id,
      name: santri.name,
      progressList: santri.progressList,
      history: santri.history,
      photoUrl: santri.photoUrl,
      tadarusHistory: santri.tadarusHistory,
      sholatRecords: [...santri.sholatRecords, record],
    );
    emit(SantriDashboardLoaded(updated));
  }
}

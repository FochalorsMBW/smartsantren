import 'package:flutter_bloc/flutter_bloc.dart';
import 'notification_state.dart';

/// Cubit for managing in-app notifications.
/// Loads mock data on construction and provides markAllRead + markRead.
class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit() : super(NotificationInitial());

  void loadNotifications() {
    final now = DateTime.now();
    final mockItems = [
      NotificationItem(
        id: '1',
        title: 'Setoran Selesai Dinilai',
        body: 'Ustadz Fulan telah menilai B pada setoran Juz 30.',
        timestamp: now.subtract(const Duration(hours: 1)),
      ),
      NotificationItem(
        id: '2',
        title: 'Pengingat Target Global',
        body: 'Admin telah memperbarui target hafalan global minggu ini.',
        timestamp: now.subtract(const Duration(hours: 3)),
      ),
      NotificationItem(
        id: '3',
        title: 'Setoran Selesai Dinilai',
        body: 'Ustadz Ahmad telah menilai A pada setoran Al-Mulk.',
        timestamp: now.subtract(const Duration(hours: 5)),
        isRead: true,
      ),
      NotificationItem(
        id: '4',
        title: 'Pengingat Target Global',
        body: 'Batas akhir target hafalan bulan ini tinggal 3 hari.',
        timestamp: now.subtract(const Duration(hours: 7)),
        isRead: true,
      ),
    ];
    emit(NotificationLoaded(mockItems));
  }

  void markAllRead() {
    final current = state;
    if (current is! NotificationLoaded) return;

    final updated = current.items.map((n) => n.copyWith(isRead: true)).toList();
    emit(NotificationLoaded(updated));
  }

  void markRead(String id) {
    final current = state;
    if (current is! NotificationLoaded) return;

    final updated =
        current.items
            .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
            .toList();
    emit(NotificationLoaded(updated));
  }
}

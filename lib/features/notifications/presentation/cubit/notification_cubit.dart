import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notification_state.dart';

/// Cubit for managing in-app notifications.
/// Stores local activity inbox items and provides markAllRead + markRead.
class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit() : super(NotificationInitial());

  static const _storageKey = 'activity_notifications_v1';
  static const int maxStoredItems = 100;

  Future<void> loadNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = prefs.getString(_storageKey);
      if (encoded == null || encoded.isEmpty) {
        emit(const NotificationLoaded([]));
        return;
      }

      final decoded = jsonDecode(encoded);
      if (decoded is! List) {
        emit(const NotificationLoaded([]));
        return;
      }

      final items =
          decoded
              .whereType<Map<String, dynamic>>()
              .map(NotificationItem.fromJson)
              .where((item) => item.id.isNotEmpty)
              .toList()
            ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

      emit(NotificationLoaded(items.take(maxStoredItems).toList()));
    } catch (_) {
      emit(const NotificationLoaded([]));
    }
  }

  Future<void> addNotification({
    String type = 'system',
    required String title,
    required String body,
  }) async {
    final current = state;
    if (current is! NotificationLoaded) {
      await loadNotifications();
    }
    final loaded = state;
    final items =
        loaded is NotificationLoaded ? loaded.items : <NotificationItem>[];
    final newItem = NotificationItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: NotificationItem.normalizeType(type),
      title: title.trim(),
      body: body.trim(),
      timestamp: DateTime.now(),
    );
    await _emitAndPersist([newItem, ...items]);
  }

  Future<void> markAllRead() async {
    final current = state;
    if (current is! NotificationLoaded) return;

    final updated = current.items.map((n) => n.copyWith(isRead: true)).toList();
    await _emitAndPersist(updated);
  }

  Future<void> markRead(String id) async {
    final current = state;
    if (current is! NotificationLoaded) return;

    final updated =
        current.items
            .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
            .toList();
    await _emitAndPersist(updated);
  }

  Future<void> _emitAndPersist(List<NotificationItem> items) async {
    final sorted =
        ([...items]..sort(
          (a, b) => b.timestamp.compareTo(a.timestamp),
        )).take(maxStoredItems).toList();
    emit(NotificationLoaded(sorted));

    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(sorted.map((item) => item.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}

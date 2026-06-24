import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/result.dart';
import '../../data/repositories/activity_repository.dart';
import 'notification_state.dart';

/// Cubit for managing in-app notifications.
/// Stores local activity inbox items and provides markAllRead + markRead.
class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit({ActivityRepository? activityRepository})
    : _activityRepository = activityRepository,
      super(NotificationInitial());

  final ActivityRepository? _activityRepository;
  static const _storageKey = 'activity_notifications_v2_blank';
  static const int maxStoredItems = 100;

  Future<void> loadNotifications() async {
    final activityRepository = _activityRepository;
    if (activityRepository != null) {
      final result = await activityRepository.fetchActivities(
        limit: maxStoredItems,
      );
      emit(
        NotificationLoaded(
          result.fold(
            (_) => const <NotificationItem>[],
            (items) =>
                items
                    .map(
                      (item) => NotificationItem(
                        id: item.id,
                        type: NotificationItem.normalizeType(item.type),
                        title: item.title,
                        body: item.body,
                        timestamp: item.timestamp,
                        isRead: item.isRead,
                      ),
                    )
                    .toList(),
          ),
        ),
      );
      return;
    }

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
    if (_activityRepository != null) {
      await loadNotifications();
      return;
    }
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

    if (_activityRepository != null) {
      (await _activityRepository.markAllRead()).getOrThrow();
    }
    final updated = current.items.map((n) => n.copyWith(isRead: true)).toList();
    await _emitAndPersist(updated);
  }

  Future<void> markRead(String id) async {
    final current = state;
    if (current is! NotificationLoaded) return;

    if (_activityRepository != null) {
      (await _activityRepository.markRead(id)).getOrThrow();
    }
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

    if (_activityRepository != null) return;
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(sorted.map((item) => item.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}

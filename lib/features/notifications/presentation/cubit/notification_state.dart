import 'package:equatable/equatable.dart';

class NotificationItem extends Equatable {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isRead;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isRead = false,
  });

  NotificationItem copyWith({bool? isRead}) => NotificationItem(
    id: id,
    title: title,
    body: body,
    timestamp: timestamp,
    isRead: isRead ?? this.isRead,
  );

  @override
  List<Object?> get props => [id, title, body, timestamp, isRead];
}

abstract class NotificationState extends Equatable {
  const NotificationState();
  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {}

class NotificationLoaded extends NotificationState {
  final List<NotificationItem> items;

  const NotificationLoaded(this.items);

  int get unreadCount => items.where((n) => !n.isRead).length;

  @override
  List<Object?> get props => [items];
}

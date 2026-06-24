class ActivityDto {
  const ActivityDto({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.isRead,
  });

  final String id;
  final String type;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isRead;

  factory ActivityDto.fromJson(Map<String, dynamic> json) => ActivityDto(
    id: json['id']?.toString() ?? '',
    type: json['type']?.toString() ?? 'system',
    title: json['title']?.toString() ?? '',
    body: json['body']?.toString() ?? '',
    timestamp:
        DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
    isRead: json['is_read'] == true,
  );
}

/// A user-saved reminder stored in Firestore. No push notification is sent.
class ReminderModel {
  final String id;
  final String userId;
  final String title;
  final DateTime date;
  final String time;
  final bool enabled;
  final DateTime? createdAt;

  const ReminderModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.date,
    required this.time,
    required this.enabled,
    this.createdAt,
  });

  DateTime get scheduledAt {
    final parts = time.split(':');
    final hour = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 9 : 9;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }
}

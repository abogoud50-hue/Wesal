import 'app_user.dart';

enum NotificationType { like, comment, follow, mention }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.user,
    required this.type,
    required this.text,
    required this.createdAt,
    this.isRead = false,
  });

  final String id;
  final AppUser user;
  final NotificationType type;
  final String text;
  final DateTime createdAt;
  final bool isRead;
}

import 'dart:typed_data';

import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/conversation.dart';
import '../models/post.dart';
import '../models/trending_topic.dart';

/// عقود الوصول للبيانات. الواجهات تتعامل معها فقط؛
/// وفي المرحلة القادمة نضيف تنفيذ Firebase ونبدّله في providers.dart.
abstract class UserRepository {
  AppUser get currentUser;
  Future<List<AppUser>> suggestedUsers();
}

abstract class PostRepository {
  Future<List<Post>> fetchFeed();
  Future<Post> create(String text, {Uint8List? imageBytes, String? imageType});
  Future<void> setLike(String postId, bool liked);
  Future<List<TrendingTopic>> trendingTopics();
}

abstract class ChatRepository {
  Future<List<Conversation>> fetchConversations();
}

abstract class NotificationRepository {
  Future<List<AppNotification>> fetchNotifications();
}

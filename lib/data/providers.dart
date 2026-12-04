import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthChangeEvent, Supabase;

import '../core/backend/backend_config.dart';
import 'supabase/supabase_repositories.dart';

import 'mock/mock_repositories.dart';
import 'models/app_notification.dart';
import 'models/app_user.dart';
import 'models/conversation.dart';
import 'models/trending_topic.dart';
import 'repositories/repositories.dart';

// ─────────────────────────────────────────────────────────────
// نقطة التبديل الوحيدة: استبدل Mock* بتنفيذ Firebase لاحقاً.
// ─────────────────────────────────────────────────────────────
/// يُعاد بناء المستودعات عند تسجيل الدخول/الخروج.
final authChangesProvider = StreamProvider<AuthChangeEvent>((ref) {
  if (!backendEnabled) return const Stream<AuthChangeEvent>.empty();
  return Supabase.instance.client.auth.onAuthStateChange
      .map((s) => s.event)
      .where((e) =>
          e == AuthChangeEvent.signedIn || e == AuthChangeEvent.signedOut);
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  ref.watch(authChangesProvider);
  return backendEnabled ? SupabaseUserRepository() : MockUserRepository();
});

final currentUserProvider = Provider<AppUser>(
  (ref) => ref.watch(userRepositoryProvider).currentUser,
);

final postRepositoryProvider = Provider<PostRepository>((ref) {
  final me = ref.watch(currentUserProvider);
  return backendEnabled
      ? SupabasePostRepository(author: me)
      : MockPostRepository(author: me);
});

final chatRepositoryProvider =
    Provider<ChatRepository>((ref) => MockChatRepository());

final notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) => MockNotificationRepository());

// ─────────────────────────────────────────────────────────────
// بيانات للقراءة فقط تستهلكها الشاشات
// ─────────────────────────────────────────────────────────────
final suggestedUsersProvider = FutureProvider<List<AppUser>>(
  (ref) => ref.watch(userRepositoryProvider).suggestedUsers(),
);

final trendingProvider = FutureProvider<List<TrendingTopic>>(
  (ref) => ref.watch(postRepositoryProvider).trendingTopics(),
);

final conversationsProvider = FutureProvider<List<Conversation>>(
  (ref) => ref.watch(chatRepositoryProvider).fetchConversations(),
);

final notificationsProvider = FutureProvider<List<AppNotification>>(
  (ref) => ref.watch(notificationRepositoryProvider).fetchNotifications(),
);

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/utils/time_ago.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../../data/models/app_notification.dart';
import '../../../data/providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('الإشعارات')),
      body: items.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => const Center(child: Text('تعذّر تحميل الإشعارات')),
        data: (list) => ListView.builder(
          itemCount: list.length,
          itemBuilder: (context, i) => _NotificationTile(list[i]),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile(this.item);

  final AppNotification item;

  IconData get _icon => switch (item.type) {
        NotificationType.like => Icons.favorite_rounded,
        NotificationType.comment => Icons.mode_comment_rounded,
        NotificationType.follow => Icons.person_add_alt_1_rounded,
        NotificationType.mention => Icons.alternate_email_rounded,
      };

  Color get _color => switch (item.type) {
        NotificationType.like => AppColors.rose,
        NotificationType.comment => AppColors.violet,
        NotificationType.follow => const Color(0xFF0E9F6E),
        NotificationType.mention => AppColors.amber,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      color: item.isRead ? null : context.colors.primary.withAlpha(16),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: Stack(
          clipBehavior: Clip.none,
          children: [
            UserAvatar(user: item.user, radius: 24),
            PositionedDirectional(
              bottom: -2,
              end: -4,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _color,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.colors.surface, width: 2),
                ),
                child: Icon(_icon, size: 11, color: Colors.white),
              ),
            ),
          ],
        ),
        title: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: item.user.name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              TextSpan(text: ' ${item.text}'),
            ],
          ),
        ),
        subtitle: Text(timeAgoAr(item.createdAt)),
      ),
    );
  }
}

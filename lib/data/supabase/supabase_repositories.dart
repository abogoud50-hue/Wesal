import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/backend/backend_config.dart';
import '../mock/mock_data.dart';
import '../models/app_user.dart';
import '../models/post.dart';
import '../models/trending_topic.dart';
import '../repositories/repositories.dart';

SupabaseClient get _db => Supabase.instance.client;

const _guest = AppUser(
    id: '', name: 'زائر', handle: 'guest', colorValue: 0xFF6A3DF0);

AppUser _fromAuth(User u) {
  final m = u.userMetadata ?? const <String, dynamic>{};
  final name = (m['name'] as String?)?.trim() ?? '';
  return AppUser(
    id: u.id,
    name: name.isEmpty ? 'مستخدم' : name,
    handle: (m['handle'] as String?) ?? u.email?.split('@').first ?? 'user',
    colorValue: (m['color'] as num?)?.toInt() ?? 0xFF6A3DF0,
  );
}

class SupabaseUserRepository implements UserRepository {
  @override
  AppUser get currentUser {
    final u = _db.auth.currentUser;
    return u == null ? _guest : _fromAuth(u);
  }

  @override
  Future<List<AppUser>> suggestedUsers() async {
    final me = currentUser;
    if (me.id.isEmpty) return const [];
    final rows = await _db.from('profiles').select().neq('id', me.id).limit(10);
    return [
      for (final r in rows)
        AppUser(
          id: r['id'] as String,
          name: r['name'] as String,
          handle: r['handle'] as String,
          colorValue: (r['color_value'] as num).toInt(),
          bio: (r['bio'] as String?) ?? '',
        ),
    ];
  }
}

class SupabasePostRepository implements PostRepository {
  SupabasePostRepository({required this.author});

  final AppUser author;

  Post _post(Map<String, dynamic> r) => Post(
        id: r['id'] as String,
        author: AppUser(
          id: r['author_id'] as String,
          name: r['author_name'] as String,
          handle: r['author_handle'] as String,
          colorValue: (r['author_color'] as num).toInt(),
        ),
        text: r['text'] as String,
        imageUrl: r['image_url'] as String?,
        createdAt: DateTime.parse(r['created_at'] as String).toLocal(),
        likes: (r['like_count'] as num?)?.toInt() ?? 0,
        comments: (r['comment_count'] as num?)?.toInt() ?? 0,
        isLiked: r['liked_by_me'] == true,
      );

  @override
  Future<List<Post>> fetchFeed() async {
    final rows = await _db
        .from('posts_feed')
        .select()
        .order('created_at', ascending: false)
        .limit(50);
    return [for (final r in rows) _post(r)];
  }

  Future<String> _upload(Uint8List bytes, String type) async {
    final token = _db.auth.currentSession?.accessToken;
    if (kUploadUrl.isEmpty || token == null) {
      throw Exception('رفع الصور غير مهيأ');
    }
    final res = await http.post(
      Uri.parse(kUploadUrl),
      headers: {'authorization': 'Bearer $token', 'content-type': type},
      body: bytes,
    );
    if (res.statusCode != 200) {
      throw Exception('فشل رفع الصورة (${res.statusCode})');
    }
    return (jsonDecode(res.body) as Map)['url'] as String;
  }

  @override
  Future<Post> create(String text,
      {Uint8List? imageBytes, String? imageType}) async {
    String? url;
    if (imageBytes != null) {
      url = await _upload(imageBytes, imageType ?? 'image/jpeg');
    }
    final row = await _db
        .from('posts')
        .insert({'text': text, 'image_url': url})
        .select('id, created_at')
        .single();
    return Post(
      id: row['id'] as String,
      author: author,
      text: text,
      imageUrl: url,
      createdAt: DateTime.parse(row['created_at'] as String).toLocal(),
    );
  }

  @override
  Future<void> setLike(String postId, bool liked) async {
    final uid = _db.auth.currentUser!.id;
    if (liked) {
      await _db.from('likes').upsert({'post_id': postId, 'user_id': uid});
    } else {
      await _db
          .from('likes')
          .delete()
          .match({'post_id': postId, 'user_id': uid});
    }
  }

  // الترندات ما زالت تجريبية في هذه المرحلة.
  @override
  Future<List<TrendingTopic>> trendingTopics() async => MockData.trending;
}

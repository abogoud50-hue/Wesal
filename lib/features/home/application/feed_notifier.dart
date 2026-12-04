import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/post.dart';
import '../../../data/providers.dart';

class FeedNotifier extends AsyncNotifier<List<Post>> {
  @override
  Future<List<Post>> build() => ref.watch(postRepositoryProvider).fetchFeed();

  Future<void> addPost(String text,
      {Uint8List? imageBytes, String? imageType}) async {
    final created = await ref
        .read(postRepositoryProvider)
        .create(text, imageBytes: imageBytes, imageType: imageType);
    final current = state.valueOrNull ?? const <Post>[];
    state = AsyncData([created, ...current]);
  }

  void _update(String id, Post Function(Post p) fn) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData([for (final p in current) p.id == id ? fn(p) : p]);
  }

  Future<void> toggleLike(String id) async {
    final current = state.valueOrNull;
    if (current == null) return;
    final post = current.firstWhere((p) => p.id == id);
    final liked = !post.isLiked;
    _update(id, (p) => p.copyWith(isLiked: liked, likes: p.likes + (liked ? 1 : -1)));
    try {
      await ref.read(postRepositoryProvider).setLike(id, liked);
    } catch (_) {
      _update(id, (p) => p.copyWith(isLiked: !liked, likes: p.likes + (liked ? -1 : 1)));
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final feedProvider =
    AsyncNotifierProvider<FeedNotifier, List<Post>>(FeedNotifier.new);

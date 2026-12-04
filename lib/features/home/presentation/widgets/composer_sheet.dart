import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/backend/backend_config.dart';
import '../../../../core/theme/theme_x.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../../data/providers.dart';
import '../../application/feed_notifier.dart';

Future<void> showComposerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const ComposerSheet(),
  );
}

class ComposerSheet extends ConsumerStatefulWidget {
  const ComposerSheet({super.key});

  @override
  ConsumerState<ComposerSheet> createState() => _ComposerSheetState();
}

class _ComposerSheetState extends ConsumerState<ComposerSheet> {
  static const int _maxLength = 280;
  final _controller = TextEditingController();
  bool _publishing = false;
  Uint8List? _bytes;
  String? _type;

  Future<void> _pick() async {
    final f = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 1600, imageQuality: 80);
    if (f == null) return;
    final bytes = await f.readAsBytes();
    final n = f.name.toLowerCase();
    setState(() {
      _bytes = bytes;
      _type = n.endsWith('.png')
          ? 'image/png'
          : n.endsWith('.webp')
              ? 'image/webp'
              : 'image/jpeg';
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _publishing) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _publishing = true);

    try {
      await ref
          .read(feedProvider.notifier)
          .addPost(text, imageBytes: _bytes, imageType: _type);
    } catch (e) {
      if (mounted) setState(() => _publishing = false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('تعذّر النشر: $e')));
      return;
    }

    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('تم نشر منشورك')));
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(user: me, radius: 20),
              const SizedBox(width: 10),
              Text(me.name,
                  style: context.textStyles.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 4,
            maxLines: 8,
            maxLength: _maxLength,
            decoration: const InputDecoration(hintText: 'شارك مرامك مع من حولك…'),
          ),
          if (_bytes != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.memory(_bytes!,
                        height: 160, width: double.infinity, fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: IconButton.filledTonal(
                      onPressed: () => setState(() => _bytes = null),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ),
                ],
              ),
            ),
          if (backendEnabled)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton(
                onPressed: _publishing ? null : _pick,
                icon: const Icon(Icons.image_outlined),
              ),
            ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (context, value, _) {
                final canPublish =
                    value.text.trim().isNotEmpty && !_publishing;
                return FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(120, 48),
                  ),
                  onPressed: canPublish ? _publish : null,
                  child: const Text('انشر'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// lib/widgets/stories_tray.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/post_model.dart';
import '../providers/feed_provider.dart';

class StoriesTray extends ConsumerWidget {
  const StoriesTray({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storiesAsync = ref.watch(storiesProvider);

    return storiesAsync.when(
      loading: () => const SizedBox(height: 106),
      error: (_, __) => const SizedBox.shrink(),
      data: (stories) => _StoriesList(stories: stories),
    );
  }
}

class _StoriesList extends StatelessWidget {
  final List<StoryModel> stories;

  const _StoriesList({required this.stories});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 106,
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFDBDBDB), width: 0.5),
        ),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        itemCount: stories.length,
        itemBuilder: (_, i) => _StoryItem(story: stories[i]),
      ),
    );
  }
}

class _StoryItem extends StatelessWidget {
  final StoryModel story;

  const _StoryItem({required this.story});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAvatar(),
            const SizedBox(height: 5),
            SizedBox(
              width: 66,
              child: Text(
                story.isOwn ? 'Your story' : story.username,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w400,
                  overflow: TextOverflow.ellipsis,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    if (story.isOwn) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          _CircleAvatar(url: story.avatarUrl, size: 62, hasRing: false),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: const Color(0xFF0095F6),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 13),
            ),
          ),
        ],
      );
    }

    return _CircleAvatar(
      url: story.avatarUrl,
      size: 62,
      hasRing: true,
      isSeen: story.isSeen,
    );
  }
}

class _CircleAvatar extends StatelessWidget {
  final String url;
  final double size;
  final bool hasRing;
  final bool isSeen;

  const _CircleAvatar({
    required this.url,
    required this.size,
    this.hasRing = false,
    this.isSeen = false,
  });

  @override
  Widget build(BuildContext context) {
    final ringGradient = isSeen
        ? const LinearGradient(
            colors: [Color(0xFFDBDBDB), Color(0xFFDBDBDB)],
          )
        : const LinearGradient(
            colors: [Color(0xFFFCAF45), Color(0xFFDD2A7B), Color(0xFF8134AF)],
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
          );

    if (!hasRing) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFDBDBDB), width: 1),
        ),
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: Colors.grey[200]),
            errorWidget: (_, __, ___) =>
                Container(color: Colors.grey[200]),
          ),
        ),
      );
    }

    return Container(
      width: size + 4,
      height: size + 4,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: ringGradient,
      ),
      child: Padding(
        padding: const EdgeInsets.all(2.5),
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
          padding: const EdgeInsets.all(2),
          child: ClipOval(
            child: CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              width: size - 4,
              height: size - 4,
              placeholder: (_, __) => Container(color: Colors.grey[200]),
              errorWidget: (_, __, ___) =>
                  Container(color: Colors.grey[300]),
            ),
          ),
        ),
      ),
    );
  }
}

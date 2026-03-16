// lib/services/post_repository.dart

import 'dart:async';
import '../models/post_model.dart';

// High-quality public image URLs (Unsplash)
const _imagePool = [
  'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800&q=80',
  'https://images.unsplash.com/photo-1494500764479-0c8f2919a3d8?w=800&q=80',
  'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?w=800&q=80',
  'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&q=80',
  'https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?w=800&q=80',
  'https://images.unsplash.com/photo-1501854140801-50d01698950b?w=800&q=80',
  'https://images.unsplash.com/photo-1518173946687-a4c8892bbd9f?w=800&q=80',
  'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=800&q=80',
  'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=800&q=80',
  'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=800&q=80',
  'https://images.unsplash.com/photo-1519681393784-d120267933ba?w=800&q=80',
  'https://images.unsplash.com/photo-1682686580391-615b1f28e5ee?w=800&q=80',
  'https://images.unsplash.com/photo-1682687219573-3d70f80c4f35?w=800&q=80',
  'https://images.unsplash.com/photo-1682695797873-aa4cb6edd613?w=800&q=80',
  'https://images.unsplash.com/photo-1523712999610-f77fbcfc3843?w=800&q=80',
];

const _avatarPool = [
  'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
  'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150&q=80',
  'https://images.unsplash.com/photo-1527980965255-d3b416303d12?w=150&q=80',
  'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150&q=80',
  'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150&q=80',
  'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&q=80',
  'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150&q=80',
  'https://images.unsplash.com/photo-1531746020798-e6953c6e8e04?w=150&q=80',
];

const _captions = [
  'Golden hour never disappoints 🌅✨',
  'Adventure awaits around every corner 🏔️',
  'Life is short, make every moment count 💫',
  'Into the wild 🌿 #nature #explore',
  'The mountains are calling and I must go 🏞️',
  'Chasing sunsets and good vibes only 🧡',
  'Find your peace in nature 🌊',
  'Lost in the right direction ✨',
  'Every sunset is an opportunity to reset 🌇',
  'Let the adventure begin 🌍',
];

const _locations = [
  'Bali, Indonesia',
  'Swiss Alps',
  'Santorini, Greece',
  'Amalfi Coast, Italy',
  'Patagonia, Argentina',
  'Kyoto, Japan',
  null,
  null,
];

const _usernames = [
  'alex.wanderer',
  'sarah.captures',
  'travel.with.mike',
  'nature.vibes',
  'emma.explores',
  'john.frames',
  'luna.photoart',
  'kai.adventures',
  'priya.travels',
  'marco.visuals',
];

class PostRepository {
  static int _idCounter = 0;

  static PostModel _generatePost(int index) {
    final userIdx = index % _avatarPool.length;
    final imgIdx = index % _imagePool.length;
    final isCarousel = index % 3 == 0; // Every 3rd post is a carousel

    final List<String> images = isCarousel
        ? [
            _imagePool[imgIdx],
            _imagePool[(imgIdx + 1) % _imagePool.length],
            _imagePool[(imgIdx + 2) % _imagePool.length],
          ]
        : [_imagePool[imgIdx]];

    final times = ['2m', '15m', '1h', '3h', '6h', '12h', '1d', '2d'];

    return PostModel(
      id: 'post_${++_idCounter}',
      user: UserModel(
        id: 'user_$userIdx',
        username: _usernames[userIdx % _usernames.length],
        avatarUrl: _avatarPool[userIdx],
        isVerified: userIdx % 4 == 0,
        hasStory: userIdx % 2 == 0,
        hasSeenStory: userIdx % 5 == 0,
      ),
      imageUrls: images,
      caption: _captions[index % _captions.length],
      likeCount: 1000 + (index * 347) % 50000,
      commentCount: 50 + (index * 13) % 2000,
      timeAgo: times[index % times.length],
      location: _locations[index % _locations.length],
      isLiked: index % 7 == 0,
      isSaved: index % 11 == 0,
    );
  }

  /// Fetch initial page of posts (simulates network latency)
  static Future<List<PostModel>> fetchInitialPosts() async {
    // Simulate 1.5s network delay
    await Future.delayed(const Duration(milliseconds: 1500));
    return List.generate(10, (i) => _generatePost(i));
  }

  /// Fetch next page of posts
  static Future<List<PostModel>> fetchMorePosts({required int page}) async {
    // Simulate 1.2s network delay for pagination
    await Future.delayed(const Duration(milliseconds: 1200));
    final start = page * 10;
    return List.generate(10, (i) => _generatePost(start + i));
  }

  /// Fetch stories
  static Future<List<StoryModel>> fetchStories() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return [
      const StoryModel(
        id: 'own',
        username: 'Your Story',
        avatarUrl:
            'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150&q=80',
        isOwn: true,
      ),
      ...List.generate(
        8,
        (i) => StoryModel(
          id: 'story_$i',
          username: _usernames[i % _usernames.length],
          avatarUrl: _avatarPool[i % _avatarPool.length],
          isSeen: i > 3,
        ),
      ),
    ];
  }
}

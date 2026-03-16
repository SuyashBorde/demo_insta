// lib/models/post_model.dart

class UserModel {
  final String id;
  final String username;
  final String avatarUrl;
  final bool isVerified;
  final bool hasStory;
  final bool hasSeenStory;

  const UserModel({
    required this.id,
    required this.username,
    required this.avatarUrl,
    this.isVerified = false,
    this.hasStory = false,
    this.hasSeenStory = false,
  });
}

class PostModel {
  final String id;
  final UserModel user;
  final List<String> imageUrls; // Multiple = carousel
  final String? caption;
  final List<String> hashtags;
  final int likeCount;
  final int commentCount;
  final String timeAgo;
  final String? location;
  bool isLiked;
  bool isSaved;

  PostModel({
    required this.id,
    required this.user,
    required this.imageUrls,
    this.caption,
    this.hashtags = const [],
    required this.likeCount,
    required this.commentCount,
    required this.timeAgo,
    this.location,
    this.isLiked = false,
    this.isSaved = false,
  });

  PostModel copyWith({
    bool? isLiked,
    bool? isSaved,
    int? likeCount,
  }) {
    return PostModel(
      id: id,
      user: user,
      imageUrls: imageUrls,
      caption: caption,
      hashtags: hashtags,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount,
      timeAgo: timeAgo,
      location: location,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}

class StoryModel {
  final String id;
  final String username;
  final String avatarUrl;
  final bool isSeen;
  final bool isOwn;

  const StoryModel({
    required this.id,
    required this.username,
    required this.avatarUrl,
    this.isSeen = false,
    this.isOwn = false,
  });
}

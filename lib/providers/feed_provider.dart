// lib/providers/feed_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/post_model.dart';
import '../services/post_repository.dart';

// ─── Feed State ───────────────────────────────────────────────────────────────

class FeedState {
  final List<PostModel> posts;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final int currentPage;
  final String? error;

  const FeedState({
    this.posts = const [],
    this.isLoading = true,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.currentPage = 0,
    this.error,
  });

  FeedState copyWith({
    List<PostModel>? posts,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    int? currentPage,
    String? error,
  }) {
    return FeedState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      error: error,
    );
  }
}

// ─── Feed Notifier ────────────────────────────────────────────────────────────

class FeedNotifier extends StateNotifier<FeedState> {
  FeedNotifier() : super(const FeedState()) {
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    state = state.copyWith(isLoading: true);
    try {
      final posts = await PostRepository.fetchInitialPosts();
      state = state.copyWith(posts: posts, isLoading: false, currentPage: 1);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true);
    try {
      final newPosts = await PostRepository.fetchMorePosts(
        page: state.currentPage,
      );
      // Simulate end of feed after 5 pages (50 posts)
      final hasMore = state.currentPage < 5;
      state = state.copyWith(
        posts: [...state.posts, ...newPosts],
        isLoadingMore: false,
        currentPage: state.currentPage + 1,
        hasMore: hasMore,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }

  void toggleLike(String postId) {
    final updatedPosts = state.posts.map((post) {
      if (post.id == postId) {
        final newLiked = !post.isLiked;
        return post.copyWith(
          isLiked: newLiked,
          likeCount: newLiked ? post.likeCount + 1 : post.likeCount - 1,
        );
      }
      return post;
    }).toList();
    state = state.copyWith(posts: updatedPosts);
  }

  void toggleSave(String postId) {
    final updatedPosts = state.posts.map((post) {
      if (post.id == postId) {
        return post.copyWith(isSaved: !post.isSaved);
      }
      return post;
    }).toList();
    state = state.copyWith(posts: updatedPosts);
  }

  Future<void> refresh() => _loadInitial();
}

// ─── Stories State ────────────────────────────────────────────────────────────

class StoriesNotifier extends StateNotifier<AsyncValue<List<StoryModel>>> {
  StoriesNotifier() : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final stories = await PostRepository.fetchStories();
      state = AsyncValue.data(stories);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

// ─── Providers ────────────────────────────────────────────────────────────────

final feedProvider = StateNotifierProvider<FeedNotifier, FeedState>(
  (ref) => FeedNotifier(),
);

final storiesProvider =
    StateNotifierProvider<StoriesNotifier, AsyncValue<List<StoryModel>>>(
      (ref) => StoriesNotifier(),
    );

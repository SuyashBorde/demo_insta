// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/feed_provider.dart';
import '../widgets/instagram_app_bar.dart';
import '../widgets/stories_tray.dart';
import '../widgets/post_card.dart';
import '../widgets/shimmer_feed.dart';
import '../widgets/custom_snackbar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final feedState = ref.read(feedProvider);
    if (feedState.isLoading || feedState.isLoadingMore) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.offset;

    // Trigger when 2 posts from the bottom (~750px per post)
    if (current >= maxScroll - 1500) {
      ref.read(feedProvider.notifier).loadMore();
    }
  }

  void _showUnimplementedSnackbar() {
    showInstagramSnackbar(
      context,
      'This feature is not yet implemented in this demo.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(feedProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: InstagramAppBar(
        onNotificationTap: _showUnimplementedSnackbar,
        onMessagesTap: _showUnimplementedSnackbar,
      ),
      body: feedState.isLoading
          ? const ShimmerFeedLoader()
          : RefreshIndicator(
              onRefresh: () => ref.read(feedProvider.notifier).refresh(),
              color: Colors.black,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  // ─── Stories Tray ────────────────────────────────────────
                  const SliverToBoxAdapter(child: StoriesTray()),

                  // ─── Divider ──────────────────────────────────────────────
                  const SliverToBoxAdapter(
                    child: Divider(height: 0.5, color: Color(0xFFDBDBDB)),
                  ),

                  // ─── Post Feed ───────────────────────────────────────────
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final posts = feedState.posts;

                        if (index < posts.length) {
                          final post = posts[index];
                          return Column(
                            children: [
                              PostCard(
                                key: ValueKey(post.id),
                                post: post,
                                onLike: () => ref
                                    .read(feedProvider.notifier)
                                    .toggleLike(post.id),
                                onSave: () => ref
                                    .read(feedProvider.notifier)
                                    .toggleSave(post.id),
                                onUnimplementedTap: _showUnimplementedSnackbar,
                              ),
                              const Divider(
                                height: 0.5,
                                color: Color(0xFFDBDBDB),
                              ),
                            ],
                          );
                        }

                        // Loading more indicator
                        if (feedState.isLoadingMore) {
                          return const _LoadMoreIndicator();
                        }

                        // End of feed
                        if (!feedState.hasMore) {
                          return const _EndOfFeedWidget();
                        }

                        return null;
                      },
                      childCount: feedState.posts.length +
                          (feedState.isLoadingMore || !feedState.hasMore
                              ? 1
                              : 0),
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: const _InstagramBottomNav(),
    );
  }
}

// ─── Bottom Navigation Bar ────────────────────────────────────────────────────

class _InstagramBottomNav extends StatelessWidget {
  const _InstagramBottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFDBDBDB), width: 0.5)),
        color: Colors.white,
      ),
      child: SafeArea(
        child: SizedBox(
          height: 49,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              _NavItem(icon: Icons.home_filled, isActive: true),
              _NavItem(icon: Icons.search),
              _NavItem(icon: Icons.add_box_outlined),
              _NavItem(icon: Icons.movie_outlined),
              _NavItem(isProfile: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData? icon;
  final bool isActive;
  final bool isProfile;

  const _NavItem({
    this.icon,
    this.isActive = false,
    this.isProfile = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isProfile) {
      return Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black, width: 1.5),
          image: const DecorationImage(
            image: NetworkImage(
              'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=80&q=80',
            ),
            fit: BoxFit.cover,
          ),
        ),
      );
    }
    return Icon(
      icon,
      size: 26,
      color: isActive ? Colors.black : Colors.black87,
      weight: isActive ? 700 : 400,
    );
  }
}

// ─── Load More / End of Feed ──────────────────────────────────────────────────

class _LoadMoreIndicator extends StatelessWidget {
  const _LoadMoreIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.black,
          ),
        ),
      ),
    );
  }
}

class _EndOfFeedWidget extends StatelessWidget {
  const _EndOfFeedWidget();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      child: Column(
        children: [
          const Icon(Icons.autorenew, size: 28, color: Color(0xFF8E8E8E)),
          const SizedBox(height: 10),
          const Text(
            "You're all caught up",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'You have seen all new posts from the past 3 days.',
            style: TextStyle(
              fontSize: 13.5,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

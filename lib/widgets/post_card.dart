// lib/widgets/post_card.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/post_model.dart';
import 'pinch_zoom_overlay.dart';

class PostCard extends StatefulWidget {
  final PostModel post;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onUnimplementedTap;

  const PostCard({
    super.key,
    required this.post,
    required this.onLike,
    required this.onSave,
    required this.onUnimplementedTap,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Double-tap like animation
  late AnimationController _heartAnimController;
  late Animation<double> _heartScaleAnim;
  late Animation<double> _heartOpacityAnim;
  bool _showHeart = false;

  @override
  void initState() {
    super.initState();
    _heartAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _heartScaleAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.3), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 20),
    ]).animate(_heartAnimController);
    _heartOpacityAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
    ]).animate(_heartAnimController);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _heartAnimController.dispose();
    super.dispose();
  }

  void _onDoubleTap() {
    if (!widget.post.isLiked) {
      widget.onLike();
      HapticFeedback.lightImpact();
    }
    setState(() => _showHeart = true);
    _heartAnimController.forward(from: 0).then((_) {
      setState(() => _showHeart = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        _buildImageSection(),
        _buildActionBar(),
        _buildLikeCount(),
        _buildCaption(),
        _buildViewComments(),
        _buildTimestamp(),
        const SizedBox(height: 2),
      ],
    );
  }

  // ─── Header ──────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Avatar with story ring
          GestureDetector(
            onTap: widget.onUnimplementedTap,
            child: _buildAvatarWithRing(),
          ),
          const SizedBox(width: 10),
          // Username + Location
          Expanded(
            child: GestureDetector(
              onTap: widget.onUnimplementedTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        widget.post.user.username,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.1,
                        ),
                      ),
                      if (widget.post.user.isVerified) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.verified,
                            size: 13, color: Color(0xFF0095F6)),
                      ],
                    ],
                  ),
                  if (widget.post.location != null)
                    Text(
                      widget.post.location!,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
            ),
          ),
          // More options
          GestureDetector(
            onTap: widget.onUnimplementedTap,
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.more_horiz, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarWithRing() {
    if (!widget.post.user.hasStory) {
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFDBDBDB), width: 1),
        ),
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: widget.post.user.avatarUrl,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    final gradient = widget.post.user.hasSeenStory
        ? const LinearGradient(
            colors: [Color(0xFFDBDBDB), Color(0xFFDBDBDB)],
          )
        : const LinearGradient(
            colors: [Color(0xFFFCAF45), Color(0xFFDD2A7B), Color(0xFF8134AF)],
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
          );

    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: gradient),
      padding: const EdgeInsets.all(2),
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        padding: const EdgeInsets.all(1.5),
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: widget.post.user.avatarUrl,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  // ─── Image / Carousel ────────────────────────────────────────────────────

  Widget _buildImageSection() {
    final isCarousel = widget.post.imageUrls.length > 1;

    return Stack(
      alignment: Alignment.center,
      children: [
        GestureDetector(
          onDoubleTap: _onDoubleTap,
          child: isCarousel
              ? SizedBox(
                  height: 375,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: widget.post.imageUrls.length,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemBuilder: (_, i) => PinchZoomOverlay(
                      child: _PostImage(url: widget.post.imageUrls[i]),
                    ),
                  ),
                )
              : PinchZoomOverlay(
                  child: _PostImage(url: widget.post.imageUrls[0]),
                ),
        ),
        // Double-tap heart overlay
        if (_showHeart)
          AnimatedBuilder(
            animation: _heartAnimController,
            builder: (_, __) => Opacity(
              opacity: _heartOpacityAnim.value,
              child: Transform.scale(
                scale: _heartScaleAnim.value,
                child: const Icon(
                  Icons.favorite,
                  color: Colors.white,
                  size: 80,
                  shadows: [Shadow(color: Colors.black38, blurRadius: 10)],
                ),
              ),
            ),
          ),
        // Carousel dot indicator
        if (isCarousel)
          Positioned(
            bottom: 10,
            child: _CarouselIndicator(
              count: widget.post.imageUrls.length,
              current: _currentPage,
            ),
          ),
        // Carousel counter badge (top right, Instagram style)
        if (isCarousel)
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_currentPage + 1}/${widget.post.imageUrls.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ─── Action Bar ──────────────────────────────────────────────────────────

  Widget _buildActionBar() {
  return Padding(
    padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
    child: Row(
      children: [
        _LikeButton(
          isLiked: widget.post.isLiked,
          onTap: () {
            HapticFeedback.lightImpact();
            widget.onLike();
          },
        ),
        const SizedBox(width: 14),

        // ── Comment: plain speech bubble (no transform/mirror) ──
        GestureDetector(
          onTap: widget.onUnimplementedTap,
          child: const _ActionIcon(icon: Icons.chat_bubble_outline, size: 24),
        ),
        const SizedBox(width: 14),

        // ── Share: paper airplane (send icon, no rotation) ──
        GestureDetector(
          onTap: widget.onUnimplementedTap,
          child: const _ActionIcon(icon: Icons.send_outlined, size: 24),
        ),

        const Spacer(),
        _SaveButton(isSaved: widget.post.isSaved, onTap: widget.onSave),
      ],
    ),
  );
}

  // ─── Like Count ──────────────────────────────────────────────────────────

  Widget _buildLikeCount() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: GestureDetector(
        onTap: widget.onUnimplementedTap,
        child: Text(
          '${_formatCount(widget.post.likeCount)} likes',
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }

  // ─── Caption ─────────────────────────────────────────────────────────────

  Widget _buildCaption() {
    final caption = widget.post.caption;
    if (caption == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 3, 12, 2),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            color: Colors.black,
            fontSize: 13.5,
            height: 1.4,
          ),
          children: [
            TextSpan(
              text: widget.post.user.username,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const TextSpan(text: ' '),
            TextSpan(text: caption),
          ],
        ),
      ),
    );
  }

  Widget _buildViewComments() {
    if (widget.post.commentCount == 0) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 3, 12, 0),
      child: GestureDetector(
        onTap: widget.onUnimplementedTap,
        child: Text(
          'View all ${_formatCount(widget.post.commentCount)} comments',
          style: const TextStyle(
            fontSize: 13.5,
            color: Color(0xFF737373),
          ),
        ),
      ),
    );
  }

  Widget _buildTimestamp() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 5, 12, 0),
      child: Text(
        widget.post.timeAgo == '1d' || widget.post.timeAgo == '2d'
            ? '${widget.post.timeAgo} ago'
            : '${widget.post.timeAgo} ago',
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFF8E8E8E),
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}

// ─── Helper Widgets ──────────────────────────────────────────────────────────

class _PostImage extends StatelessWidget {
  final String url;

  const _PostImage({required this.url});

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      width: double.infinity,
      height: 375,
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(
        height: 375,
        color: Colors.grey[200],
      ),
      errorWidget: (_, __, ___) => Container(
        height: 375,
        color: Colors.grey[200],
        child: const Icon(Icons.broken_image_outlined,
            size: 40, color: Colors.grey),
      ),
    );
  }
}

class _CarouselIndicator extends StatelessWidget {
  final int count;
  final int current;

  const _CarouselIndicator({required this.count, required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        count,
        (i) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: i == current ? 8 : 6,
          height: i == current ? 8 : 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i == current
                ? const Color(0xFF0095F6)
                : Colors.white.withOpacity(0.7),
          ),
        ),
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final double size;

  const _ActionIcon({required this.icon, required this.size});

  @override
  Widget build(BuildContext context) {
    return Icon(icon, size: size, color: Colors.black);
  }
}

// ─── Animated Like Button ────────────────────────────────────────────────────

class _LikeButton extends StatefulWidget {
  final bool isLiked;
  final VoidCallback onTap;

  const _LikeButton({required this.isLiked, required this.onTap});

  @override
  State<_LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<_LikeButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.0), weight: 60),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(_LikeButton old) {
    super.didUpdateWidget(old);
    if (widget.isLiked != old.isLiked && widget.isLiked) {
      _controller.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) => Transform.scale(
          scale: _scaleAnim.value,
          child: Icon(
            widget.isLiked ? Icons.favorite : Icons.favorite_border,
            size: 26,
            color: widget.isLiked ? Colors.red : Colors.black,
          ),
        ),
      ),
    );
  }
}

// ─── Animated Save Button ────────────────────────────────────────────────────

class _SaveButton extends StatefulWidget {
  final bool isSaved;
  final VoidCallback onTap;

  const _SaveButton({required this.isSaved, required this.onTap});

  @override
  State<_SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<_SaveButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scaleAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 60),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(_SaveButton old) {
    super.didUpdateWidget(old);
    if (widget.isSaved != old.isSaved) {
      _controller.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        widget.onTap();
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) => Transform.scale(
          scale: _scaleAnim.value,
          child: Icon(
            widget.isSaved ? Icons.bookmark : Icons.bookmark_border,
            size: 26,
            color: Colors.black,
          ),
        ),
      ),
    );
  }
}

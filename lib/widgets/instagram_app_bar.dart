// lib/widgets/instagram_app_bar.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class InstagramAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onNotificationTap;
  final VoidCallback onMessagesTap;

  const InstagramAppBar({
    super.key,
    required this.onNotificationTap,
    required this.onMessagesTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(44);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      titleSpacing: 0,
      title: const _InstagramLogo(),
      leading: IconButton(
        onPressed: onNotificationTap,
        icon: const Icon(Icons.add, color: Colors.black, size: 26),
      ),
      actions: [
        IconButton(
          onPressed: onNotificationTap,
          icon: const _HeartIcon(),
          padding: const EdgeInsets.all(8),
        ),
        IconButton(
          onPressed: onMessagesTap,
          icon: const _MessengerIcon(),
          padding: const EdgeInsets.all(8),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

// ─── Custom Instagram Logo ─────────────────────────────────────────────────

class _InstagramLogo extends StatelessWidget {
  const _InstagramLogo();

  @override
  Widget build(BuildContext context) {
    return Text(
      'Instagram',
      style: GoogleFonts.grandHotel(
        fontSize: 32,
        fontWeight: FontWeight.w400,
        color: Colors.black,
      ),
    );
  }
}

// ─── Notification Heart Icon ──────────────────────────────────────────────

class _HeartIcon extends StatelessWidget {
  const _HeartIcon();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(Icons.favorite_border, color: Colors.black, size: 26),
        Positioned(
          top: -2,
          right: -2,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFFFF3040),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Messenger Paper Plane Icon ───────────────────────────────────────────

class _MessengerIcon extends StatelessWidget {
  const _MessengerIcon();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Transform.rotate(
          angle: -0.3,
          child: const Icon(Icons.send_outlined, color: Colors.black, size: 24),
        ),
        Positioned(
          top: -4,
          right: -4,
          child: Container(
            width: 16,
            height: 16,
            decoration: const BoxDecoration(
              color: Color(0xFFFF3040),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                '3',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// lib/widgets/pinch_zoom_overlay.dart

import 'package:flutter/material.dart';

class PinchZoomOverlay extends StatefulWidget {
  final Widget child;

  const PinchZoomOverlay({super.key, required this.child});

  @override
  State<PinchZoomOverlay> createState() => _PinchZoomOverlayState();
}

class _PinchZoomOverlayState extends State<PinchZoomOverlay>
    with SingleTickerProviderStateMixin {
  final _key = GlobalKey();
  OverlayEntry? _entry;

  double _scale = 1.0;
  double _baseScale = 1.0;
  Offset _offset = Offset.zero;
  Offset _baseOffset = Offset.zero;

  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  late Animation<Offset> _offsetAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
  }

  @override
  void dispose() {
    _removeOverlay();
    _animController.dispose();
    super.dispose();
  }

  Rect? _getWidgetRect() {
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    final pos = box.localToGlobal(Offset.zero);
    return pos & box.size;
  }

  void _showOverlay(Rect rect) {
    if (_entry != null) return;
    _entry = OverlayEntry(builder: (_) => _buildOverlay(rect));
    Overlay.of(context).insert(_entry!);
  }

  void _removeOverlay() {
    _entry?.remove();
    _entry = null;
  }

  Widget _buildOverlay(Rect rect) {
    return AnimatedBuilder(
      animation: _animController,
      builder: (_, __) {
        final scale = _animController.isAnimating ? _scaleAnim.value : _scale;
        final offset =
            _animController.isAnimating ? _offsetAnim.value : _offset;
        final opacity = ((scale - 1.0) / 4.0).clamp(0.0, 0.85);
        return Stack(
          children: [
            Opacity(
              opacity: opacity,
              child: Container(color: Colors.black),
            ),
            Positioned(
              left: rect.left,
              top: rect.top,
              width: rect.width,
              height: rect.height,
              child: Transform.translate(
                offset: offset,
                child: Transform.scale(
                  scale: scale,
                  child: widget.child,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _onScaleStart(ScaleStartDetails d) {
    _animController.stop();
    _baseScale = _scale;
    _baseOffset = _offset;
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    final newScale = (_baseScale * d.scale).clamp(1.0, 5.0);
    final newOffset = _baseOffset + d.focalPointDelta;

    if (newScale > 1.0) {
      final rect = _getWidgetRect();
      if (rect != null) _showOverlay(rect);
    }

    _scale = newScale;
    _offset = newOffset;
    _entry?.markNeedsBuild();
    if (mounted) setState(() {});
  }

  void _onScaleEnd(ScaleEndDetails d) {
    if (_scale <= 1.0) return;

    _scaleAnim = Tween<double>(begin: _scale, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _offsetAnim = Tween<Offset>(begin: _offset, end: Offset.zero).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );

    _animController.forward(from: 0).then((_) {
      _scale = 1.0;
      _offset = Offset.zero;
      _removeOverlay();
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onScaleStart: _onScaleStart,
      onScaleUpdate: _onScaleUpdate,
      onScaleEnd: _onScaleEnd,
      child: AnimatedOpacity(
        opacity: _scale > 1.0 ? 0.0 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(key: _key, child: widget.child),
      ),
    );
  }
}

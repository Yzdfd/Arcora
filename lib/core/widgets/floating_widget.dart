import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Membuat anaknya melayang naik-turun pelan (dipakai pada maskot).
/// [DITAMBAH v1] Memberi kesan hidup pada halaman login & splash.
class FloatingWidget extends StatefulWidget {
  const FloatingWidget({super.key, required this.child, this.distance = 8});

  final Widget child;

  /// Jarak naik-turun dalam piksel.
  final double distance;

  @override
  State<FloatingWidget> createState() => _FloatingWidgetState();
}

class _FloatingWidgetState extends State<FloatingWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, math.sin(_controller.value * 2 * math.pi) * widget.distance),
        child: child,
      ),
    );
  }
}

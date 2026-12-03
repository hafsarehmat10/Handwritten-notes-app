import 'package:flutter/material.dart';

class AppBrandLogo extends StatelessWidget {
  final double size;
  final bool showSubtleGlow;

  const AppBrandLogo({
    super.key,
    this.size = 96,
    this.showSubtleGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: showSubtleGlow
            ? [
                BoxShadow(
                  color: const Color(0xFF6C5CE7).withOpacity(0.22),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Notebook icon
          Container(
            width: size * 0.56,
            height: size * 0.66,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(size * 0.12),
              border: Border.all(color: const Color(0xFF4834D4), width: 2.5),
            ),
            padding: EdgeInsets.all(size * 0.1),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _line(size * 0.30),
                _line(size * 0.25),
                _line(size * 0.28),
                _line(size * 0.18),
              ],
            ),
          ),
          // Pen overlay
          Positioned(
            right: size * 0.14,
            bottom: size * 0.14,
            child: Transform.rotate(
              angle: -0.65,
              child: Container(
                padding: EdgeInsets.all(size * 0.06),
                decoration: BoxDecoration(
                  color: const Color(0xFF4834D4),
                  borderRadius: BorderRadius.circular(size * 0.08),
                ),
                child: Icon(
                  Icons.edit_rounded,
                  color: const Color(0xFFFFD166),
                  size: size * 0.24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(double w) {
    return Container(
      width: w,
      height: 2.6,
      decoration: BoxDecoration(
        color: const Color(0xFF6C5CE7),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../models/app_models.dart';

class HandwritingCanvasPainter extends CustomPainter {
  final List<DrawingStroke> strokes;
  final DrawingStroke? activeStroke;
  final Color bgColor;

  HandwritingCanvasPainter({
    required this.strokes,
    this.activeStroke,
    required this.bgColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final all = [...strokes, if (activeStroke != null) activeStroke!];

    for (final stroke in all) {
      if (stroke.points.isEmpty) continue;

      final paint = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (stroke.tool == PenTool.eraser) {
        paint.color = bgColor;
        paint.strokeWidth = stroke.strokeWidth * 2.5;
      } else if (stroke.tool == PenTool.highlighter) {
        paint.color = stroke.color.withOpacity(0.35);
        paint.strokeWidth = stroke.strokeWidth * 3.0;
      } else {
        paint.color = stroke.color;
        paint.strokeWidth = stroke.strokeWidth;
      }

      if (stroke.tool == PenTool.shape && stroke.points.length >= 2) {
        final rect = Rect.fromPoints(
          stroke.points.first.toOffset(),
          stroke.points.last.toOffset(),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(10)),
          paint,
        );
        continue;
      }

      if (stroke.points.length == 1) {
        canvas.drawCircle(
          stroke.points.first.toOffset(),
          paint.strokeWidth / 2,
          paint..style = PaintingStyle.fill,
        );
        continue;
      }

      final path = Path()
        ..moveTo(stroke.points.first.x, stroke.points.first.y);
      for (int i = 1; i < stroke.points.length - 1; i++) {
        final p0 = stroke.points[i];
        final p1 = stroke.points[i + 1];
        path.quadraticBezierTo(
          p0.x,
          p0.y,
          (p0.x + p1.x) / 2,
          (p0.y + p1.y) / 2,
        );
      }
      path.lineTo(stroke.points.last.x, stroke.points.last.y);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant HandwritingCanvasPainter oldDelegate) => true;
}

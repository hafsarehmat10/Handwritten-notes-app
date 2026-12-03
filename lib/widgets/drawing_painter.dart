import 'package:flutter/material.dart';
import '../models/note_model.dart';

class PaperBackgroundPainter extends CustomPainter {
  final PaperTemplate template;
  final bool isDark;

  PaperBackgroundPainter({required this.template, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    if (template == PaperTemplate.blank) return;

    final paint = Paint()
      ..color = (isDark ? Colors.white : Colors.indigo).withOpacity(0.11)
      ..strokeWidth = 1.0;

    const double spacing = 28.0;

    if (template == PaperTemplate.lined) {
      for (double y = spacing; y < size.height; y += spacing) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
      final marginPaint = Paint()
        ..color = Colors.redAccent.withOpacity(0.22)
        ..strokeWidth = 1.2;
      canvas.drawLine(const Offset(44, 0), Offset(44, size.height), marginPaint);
    } else if (template == PaperTemplate.grid) {
      for (double y = spacing; y < size.height; y += spacing) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
      for (double x = spacing; x < size.width; x += spacing) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      }
    } else if (template == PaperTemplate.dotted) {
      final dotPaint = Paint()
        ..color = (isDark ? Colors.white : Colors.indigo).withOpacity(0.22)
        ..style = PaintingStyle.fill;
      for (double y = spacing; y < size.height; y += spacing) {
        for (double x = spacing; x < size.width; x += spacing) {
          canvas.drawCircle(Offset(x, y), 1.4, dotPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant PaperBackgroundPainter oldDelegate) =>
      oldDelegate.template != template || oldDelegate.isDark != isDark;
}

class HandwritingPainter extends CustomPainter {
  final List<DrawingStroke> strokes;
  final DrawingStroke? activeStroke;
  final Color canvasBackgroundColor;

  HandwritingPainter({
    required this.strokes,
    this.activeStroke,
    required this.canvasBackgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final allStrokes = [
      ...strokes,
      if (activeStroke != null) activeStroke!,
    ];

    for (final stroke in allStrokes) {
      if (stroke.points.isEmpty) continue;

      final paint = Paint()
        ..strokeCap = stroke.toolType == PenToolType.highlighter
            ? StrokeCap.square
            : StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (stroke.toolType == PenToolType.eraser) {
        paint.color = canvasBackgroundColor;
        paint.strokeWidth = stroke.strokeWidth * 2.2;
      } else if (stroke.toolType == PenToolType.highlighter) {
        paint.color = stroke.color.withOpacity(0.32);
        paint.strokeWidth = stroke.strokeWidth * 2.8;
      } else if (stroke.toolType == PenToolType.marker) {
        paint.color = stroke.color.withOpacity(0.88);
        paint.strokeWidth = stroke.strokeWidth * 1.6;
      } else {
        paint.color = stroke.color;
        paint.strokeWidth = stroke.strokeWidth;
      }

      if (stroke.points.length == 1) {
        final p = stroke.points.first.toOffset();
        canvas.drawCircle(
          p,
          paint.strokeWidth / 2,
          paint..style = PaintingStyle.fill,
        );
        continue;
      }

      final path = Path();
      path.moveTo(stroke.points.first.x, stroke.points.first.y);

      for (int i = 1; i < stroke.points.length - 1; i++) {
        final p0 = stroke.points[i];
        final p1 = stroke.points[i + 1];
        final midX = (p0.x + p1.x) / 2;
        final midY = (p0.y + p1.y) / 2;
        path.quadraticBezierTo(p0.x, p0.y, midX, midY);
      }

      final last = stroke.points.last;
      path.lineTo(last.x, last.y);

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant HandwritingPainter oldDelegate) => true;
}

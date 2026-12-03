import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import '../widgets/handwriting_painter.dart';

class HandwritingEditorScreen extends StatefulWidget {
  final List<DrawingStroke> initialStrokes;

  const HandwritingEditorScreen({
    super.key,
    this.initialStrokes = const [],
  });

  @override
  State<HandwritingEditorScreen> createState() =>
      _HandwritingEditorScreenState();
}

class _HandwritingEditorScreenState extends State<HandwritingEditorScreen> {
  late List<DrawingStroke> _strokes;
  final List<DrawingStroke> _redoStack = [];
  DrawingStroke? _current;

  PenTool _tool = PenTool.pen;
  Color _color = AppTheme.penColors[0];
  double _width = 3.5;

  @override
  void initState() {
    super.initState();
    _strokes = List.from(widget.initialStrokes);
  }

  void _start(DragStartDetails d) {
    setState(() {
      _redoStack.clear();
      _current = DrawingStroke(
        points: [StrokePoint(d.localPosition.dx, d.localPosition.dy)],
        colorValue: _color.value,
        strokeWidth: _width,
        tool: _tool,
      );
    });
  }

  void _update(DragUpdateDetails d) {
    if (_current == null) return;
    setState(() {
      _current = DrawingStroke(
        points: [
          ..._current!.points,
          StrokePoint(d.localPosition.dx, d.localPosition.dy),
        ],
        colorValue: _current!.colorValue,
        strokeWidth: _current!.strokeWidth,
        tool: _current!.tool,
      );
    });
  }

  void _end(DragEndDetails _) {
    if (_current == null) return;
    setState(() {
      _strokes.add(_current!);
      _current = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canvasBg = isDark ? const Color(0xFF1A1B2E) : Colors.white;
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _topTool(Icons.edit_rounded, PenTool.pen),
            _topTool(Icons.highlight_rounded, PenTool.highlighter),
            _topTool(Icons.crop_square_rounded, PenTool.shape),
            _topTool(Icons.auto_fix_normal_rounded, PenTool.eraser),
            IconButton(
              icon: const Icon(Icons.undo_rounded, size: 20),
              onPressed: _strokes.isEmpty
                  ? null
                  : () => setState(() => _redoStack.add(_strokes.removeLast())),
            ),
            IconButton(
              icon: const Icon(Icons.redo_rounded, size: 20),
              onPressed: _redoStack.isEmpty
                  ? null
                  : () => setState(() => _redoStack.add(_redoStack.removeLast())),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, _strokes),
            child: const Text(
              'Done',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: canvasBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.withOpacity(0.2)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: GestureDetector(
                  onPanStart: _start,
                  onPanUpdate: _update,
                  onPanEnd: _end,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomPaint(
                        painter: HandwritingCanvasPainter(
                          strokes: _strokes,
                          activeStroke: _current,
                          bgColor: canvasBg,
                        ),
                      ),
                      if (_strokes.isEmpty && _current == null)
                        Center(
                          child: IgnorePointer(
                            child: Text(
                              'Dream Big\nDraw or write freely here',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                fontStyle: FontStyle.italic,
                                color: Colors.grey.withOpacity(0.45),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: AppTheme.penColors.map((c) {
                    final selected = _color.value == c.value;
                    return GestureDetector(
                      onTap: () => setState(() => _color = c),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? primary : Colors.grey.shade300,
                            width: selected ? 3 : 1,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.circle, size: 10),
                    Expanded(
                      child: Slider(
                        value: _width,
                        min: 1.5,
                        max: 14.0,
                        onChanged: (v) => setState(() => _width = v),
                      ),
                    ),
                    const Icon(Icons.circle, size: 22),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topTool(IconData icon, PenTool t) {
    final active = _tool == t;
    final primary = Theme.of(context).colorScheme.primary;
    return IconButton(
      onPressed: () => setState(() => _tool = t),
      icon: Icon(
        icon,
        size: 20,
        color: active ? primary : Colors.grey,
      ),
    );
  }
}
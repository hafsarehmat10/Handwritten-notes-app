
import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../models/note_model.dart' as legacy;
import '../theme/app_theme.dart';
import '../widgets/drawing_painter.dart';
import '../widgets/handwriting_painter.dart';

class HandwritingCanvasResult {
  final List<DrawingStroke> strokes;
  final legacy.PaperTemplate template;

  HandwritingCanvasResult({
    required this.strokes,
    required this.template,
  });
}

class HandwritingCanvasScreen extends StatefulWidget {
  final List<DrawingStroke> initialStrokes;
  final legacy.PaperTemplate initialTemplate;

  const HandwritingCanvasScreen({
    super.key,
    required this.initialStrokes,
    this.initialTemplate = legacy.PaperTemplate.blank,
  });

  @override
  State<HandwritingCanvasScreen> createState() =>
      _HandwritingCanvasScreenState();
}

class _HandwritingCanvasScreenState
    extends State<HandwritingCanvasScreen> {
  late List<DrawingStroke> _strokes;
  final List<DrawingStroke> _redoStack = [];

  DrawingStroke? _currentStroke;

  PenTool _selectedTool = PenTool.pen;
  Color _selectedColor = AppTheme.penColors[0];
  double _strokeWidth = 3.5;

  late legacy.PaperTemplate _paperTemplate;

  @override
  void initState() {
    super.initState();
    _strokes = List.from(widget.initialStrokes);
    _paperTemplate = widget.initialTemplate;
  }

  String _templateLabel(legacy.PaperTemplate template) {
    final name = template.name;
    if (name.isEmpty) return name;

    return name[0].toUpperCase() + name.substring(1);
  }

  void _onPanStart(DragStartDetails details) {
    final point = StrokePoint(
      details.localPosition.dx,
      details.localPosition.dy,
    );

    setState(() {
      _redoStack.clear();

      _currentStroke = DrawingStroke(
        points: [point],
        colorValue: _selectedColor.toARGB32(),
        strokeWidth: _strokeWidth,
        tool: _selectedTool,
      );
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_currentStroke == null) return;

    final point = StrokePoint(
      details.localPosition.dx,
      details.localPosition.dy,
    );

    setState(() {
      _currentStroke = DrawingStroke(
        points: [..._currentStroke!.points, point],
        colorValue: _currentStroke!.colorValue,
        strokeWidth: _currentStroke!.strokeWidth,
        tool: _currentStroke!.tool,
      );
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_currentStroke == null) return;

    setState(() {
      _strokes.add(_currentStroke!);
      _currentStroke = null;
    });
  }

  void _undo() {
    if (_strokes.isEmpty) return;

    setState(() {
      _redoStack.add(_strokes.removeLast());
    });
  }

  void _redo() {
    if (_redoStack.isEmpty) return;

    setState(() {
      _strokes.add(_redoStack.removeLast());
    });
  }

  void _clearCanvas() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Canvas?'),
        content: const Text(
          'This will erase all handwritten strokes on this page.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                _strokes.clear();
                _redoStack.clear();
                _currentStroke = null;
              });

              Navigator.pop(ctx);
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final canvasBg = isDark
        ? const Color(0xFF141724)
        : Colors.white;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Handwriting Studio'),
        actions: [
          IconButton(
            tooltip: 'Undo',
            onPressed: _strokes.isEmpty ? null : _undo,
            icon: const Icon(Icons.undo_rounded),
          ),
          IconButton(
            tooltip: 'Redo',
            onPressed: _redoStack.isEmpty ? null : _redo,
            icon: const Icon(Icons.redo_rounded),
          ),
          IconButton(
            tooltip: 'Clear',
            onPressed: _strokes.isEmpty ? null : _clearCanvas,
            icon: const Icon(Icons.delete_sweep_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: () {
                Navigator.pop(
                  context,
                  HandwritingCanvasResult(
                    strokes: List.from(_strokes),
                    template: _paperTemplate,
                  ),
                );
              },
              icon: const Icon(
                Icons.check_rounded,
                size: 18,
              ),
              label: const Text('Done'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text(
                  'Paper:',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: legacy.PaperTemplate.values.map((template) {
                      final selected = _paperTemplate == template;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(_templateLabel(template)),
                          selected: selected,
                          onSelected: (_) {
                            setState(() {
                              _paperTemplate = template;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: canvasBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.12)
                      : Colors.black.withValues(alpha: 0.08),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: GestureDetector(
                  onPanStart: _onPanStart,
                  onPanUpdate: _onPanUpdate,
                  onPanEnd: _onPanEnd,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomPaint(
                        painter: PaperBackgroundPainter(
                          template: _paperTemplate,
                          isDark: isDark,
                        ),
                      ),
                      CustomPaint(
                        painter: HandwritingCanvasPainter(
                          strokes: _strokes,
                          activeStroke: _currentStroke,
                          bgColor: canvasBg,
                        ),
                      ),
                      if (_strokes.isEmpty && _currentStroke == null)
                        Center(
                          child: IgnorePointer(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.gesture_rounded,
                                  size: 42,
                                  color: Colors.grey.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Write or sketch freely with finger or stylus',
                                  style: TextStyle(
                                    color: Colors.grey.withValues(
                                      alpha: 0.6,
                                    ),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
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
            margin: const EdgeInsets.fromLTRB(14, 6, 14, 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildToolButton(
                      icon: Icons.edit_rounded,
                      label: 'Pen',
                      type: PenTool.pen,
                    ),
                    _buildToolButton(
                      icon: Icons.highlight_rounded,
                      label: 'Highlight',
                      type: PenTool.highlighter,
                    ),
                    _buildToolButton(
                      icon: Icons.crop_square_rounded,
                      label: 'Shape',
                      type: PenTool.shape,
                    ),
                    _buildToolButton(
                      icon: Icons.auto_fix_normal_rounded,
                      label: 'Eraser',
                      type: PenTool.eraser,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.line_weight_rounded,
                      size: 18,
                    ),
                    Expanded(
                      child: Slider(
                        value: _strokeWidth,
                        min: 1.5,
                        max: 14.0,
                        onChanged: (value) {
                          setState(() {
                            _strokeWidth = value;
                          });
                        },
                      ),
                    ),
                    SizedBox(
                      width: 28,
                      child: Text(
                        _strokeWidth.toStringAsFixed(0),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_selectedTool != PenTool.eraser)
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: AppTheme.penColors.length,
                      separatorBuilder: (context, index) =>
                      const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final color = AppTheme.penColors[index];

                        final isSelected =
                            _selectedColor.toARGB32() ==
                                color.toARGB32();

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedColor = color;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? Theme.of(context)
                                    .colorScheme.primary
                                    : Colors.grey.withValues(alpha: 0.4),
                                width: isSelected ? 3 : 1.2,
                              ),
                            ),
                            child: isSelected
                                ? Icon(
                              Icons.check,
                              size: 16,
                              color: color.computeLuminance() > 0.5
                                  ? Colors.black
                                  : Colors.white,
                            )
                                : null,
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String label,
    required PenTool type,
  }) {
    final isSelected = _selectedTool == type;
    final primary = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTool = type;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? primary.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? primary : Colors.grey,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isSelected
                    ? FontWeight.w700
                    : FontWeight.w500,
                color: isSelected ? primary : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

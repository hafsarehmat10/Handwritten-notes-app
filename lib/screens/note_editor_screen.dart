import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/app_state_service.dart';
import '../theme/app_theme.dart';
import 'handwriting_editor_screen.dart';

class NoteEditorScreen extends StatefulWidget {
  final AppStateService appState;
  final NoteItem? existingNote;
  final String? defaultFolder;

  const NoteEditorScreen({
    super.key,
    required this.appState,
    this.existingNote,
    this.defaultFolder,
  });

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late TextEditingController _titleCtrl;
  late TextEditingController _bodyCtrl;
  late int _accentColor;
  late bool _isFavorite;
  late String _folderName;
  late List<DrawingStroke> _strokes;

  bool _isBold = false;
  bool _isItalic = false;
  bool _isUnderline = false;

  @override
  void initState() {
    super.initState();
    final n = widget.existingNote;
    _titleCtrl = TextEditingController(text: n?.title ?? '');
    _bodyCtrl = TextEditingController(text: n?.content ?? '');
    _accentColor = n?.accentColorValue ?? 0xFF6C5CE7;
    _isFavorite = n?.isFavorite ?? false;
    _folderName = n?.folderName ?? widget.defaultFolder ?? 'Study';
    _strokes = List.from(n?.strokes ?? []);
  }

  void _insertBullet(String prefix) {
    final text = _bodyCtrl.text;
    final pos = _bodyCtrl.selection.baseOffset >= 0
        ? _bodyCtrl.selection.baseOffset
        : text.length;
    final updated = '${text.substring(0, pos)}$prefix${text.substring(pos)}';
    _bodyCtrl.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: pos + prefix.length),
    );
  }

  Future<void> _openHandwriting() async {
    final result = await Navigator.push<List<DrawingStroke>>(
      context,
      MaterialPageRoute(
        builder: (_) => HandwritingEditorScreen(initialStrokes: _strokes),
      ),
    );
    if (result != null) {
      setState(() => _strokes = result);
    }
  }

  Future<void> _saveNote() async {
    final title = _titleCtrl.text.trim();
    final content = _bodyCtrl.text.trim();
    if (title.isEmpty && content.isEmpty && _strokes.isEmpty) {
      Navigator.pop(context);
      return;
    }

    final note = NoteItem(
      id: widget.existingNote?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: title.isEmpty ? 'My Notes' : title,
      content: content,
      folderName: _folderName,
      type: _strokes.isNotEmpty
          ? NoteType.handwritten
          : (widget.existingNote?.type ?? NoteType.text),
      accentColorValue: _accentColor,
      isPinned: widget.existingNote?.isPinned ?? false,
      isFavorite: _isFavorite,
      updatedAt: DateTime.now(),
      strokes: _strokes,
      scannedImagePath: widget.existingNote?.scannedImagePath,
      isSampleScan: widget.existingNote?.isSampleScan ?? false,
    );

    await widget.appState.addOrUpdateNote(note);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: _saveNote,
        ),
        title: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: widget.appState.folders.any((f) => f.name == _folderName)
                ? _folderName
                : widget.appState.folders.first.name,
            items: widget.appState.folders
                .map(
                  (f) => DropdownMenuItem(
                value: f.name,
                child: Text(
                  f.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _folderName = v);
            },
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Favorite',
            onPressed: () => setState(() => _isFavorite = !_isFavorite),
            icon: Icon(
              _isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
              color: _isFavorite ? Colors.amber : null,
            ),
          ),
          IconButton(
            tooltip: 'Handwriting Canvas',
            onPressed: _openHandwriting,
            icon: const Icon(Icons.gesture_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: FilledButton(
              onPressed: _saveNote,
              child: const Text('Save'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _titleCtrl,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'My Notes',
                      border: InputBorder.none,
                    ),
                  ),
                  const Divider(height: 16),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        IconButton(
                          onPressed: () => setState(() => _isBold = !_isBold),
                          icon: Icon(
                            Icons.format_bold_rounded,
                            color: _isBold ? primary : null,
                          ),
                        ),
                        IconButton(
                          onPressed: () =>
                              setState(() => _isItalic = !_isItalic),
                          icon: Icon(
                            Icons.format_italic_rounded,
                            color: _isItalic ? primary : null,
                          ),
                        ),
                        IconButton(
                          onPressed: () =>
                              setState(() => _isUnderline = !_isUnderline),
                          icon: Icon(
                            Icons.format_underline_rounded,
                            color: _isUnderline ? primary : null,
                          ),
                        ),
                        IconButton(
                          onPressed: () => _insertBullet('\n[x] '),
                          icon: const Icon(Icons.check_box_outlined),
                        ),
                        IconButton(
                          onPressed: () => _insertBullet('\n- '),
                          icon: const Icon(Icons.format_list_bulleted_rounded),
                        ),
                        IconButton(
                          onPressed: _openHandwriting,
                          icon: const Icon(Icons.draw_rounded),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_strokes.isNotEmpty)
                    GestureDetector(
                      onTap: _openHandwriting,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.brush_rounded, color: primary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Handwritten Sketch Attached (${_strokes.length} strokes) - Tap to edit',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  TextField(
                    controller: _bodyCtrl,
                    maxLines: null,
                    minLines: 10,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.55,
                      fontWeight:
                      _isBold ? FontWeight.bold : FontWeight.normal,
                      fontStyle:
                      _isItalic ? FontStyle.italic : FontStyle.normal,
                      decoration: _isUnderline
                          ? TextDecoration.underline
                          : TextDecoration.none,
                    ),
                    decoration: const InputDecoration(
                      hintText:
                      'This is a beautiful notes app with amazing features! Start typing here...',
                      border: InputBorder.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                top: BorderSide(color: Colors.grey.withOpacity(0.18)),
              ),
            ),
            child: Row(
              children: [
                ...AppTheme.noteAccentColors.map((color) {
                  final selected = _accentColor == color.value;
                  return GestureDetector(
                    onTap: () => setState(() => _accentColor = color.value),
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected ? Colors.black : Colors.transparent,
                          width: 2.2,
                        ),
                      ),
                    ),
                  );
                }),
                const Spacer(),
                IconButton.filled(
                  onPressed: _openHandwriting,
                  icon: const Icon(Icons.edit_rounded, size: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note_model.dart';

class StorageService {
  static const String _notesKey = 'handwritten_notes_v1';
  static const String _themeKey = 'is_dark_mode_v1';

  Future<List<NoteModel>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_notesKey);
    if (raw == null || raw.isEmpty) {
      final sampleNotes = _createInitialSamples();
      await saveNotes(sampleNotes);
      return sampleNotes;
    }
    try {
      return NoteModel.decodeList(raw);
    } catch (_) {
      return _createInitialSamples();
    }
  }

  Future<void> saveNotes(List<NoteModel> notes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_notesKey, NoteModel.encodeList(notes));
  }

  Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_themeKey) ?? false;
  }

  Future<void> saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDark);
  }

  List<NoteModel> _createInitialSamples() {
    final now = DateTime.now();
    return [
      NoteModel(
        id: 'welcome_1',
        title: 'Welcome to InkFlow Studio ✨',
        content:
            'Write clean, structured notes by typing OR switch to the Handwritten Canvas to sketch diagrams, lecture notes, and signatures with Pen, Marker, Highlighter, and Eraser tools!',
        category: 'Study',
        tags: ['Flutter', 'Guide', 'UI'],
        checklist: [
          ChecklistItem(id: 'c1', text: 'Try typing formatted paragraphs', isDone: true),
          ChecklistItem(id: 'c2', text: 'Open Handwritten Canvas & draw', isDone: false),
          ChecklistItem(id: 'c3', text: 'Switch between Grid, Lined & Dotted paper', isDone: false),
        ],
        strokes: [
          DrawingStroke(
            points: [
              StrokePoint(30, 60),
              StrokePoint(60, 25),
              StrokePoint(95, 65),
              StrokePoint(135, 20),
              StrokePoint(175, 60),
              StrokePoint(215, 30),
            ],
            colorValue: 0xFF5B4FE9,
            strokeWidth: 4.5,
            toolType: PenToolType.pen,
          ),
          DrawingStroke(
            points: [
              StrokePoint(25, 80),
              StrokePoint(225, 80),
            ],
            colorValue: 0xFF00BFA6,
            strokeWidth: 10.0,
            toolType: PenToolType.highlighter,
          ),
        ],
        paperTemplate: PaperTemplate.dotted,
        colorIndex: 3,
        isPinned: true,
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(minutes: 15)),
      ),
      NoteModel(
        id: 'welcome_2',
        title: 'Computer Networks Lecture Notes',
        content:
            'Key Concepts:\n• RIP v2 uses multicast 224.0.0.9 for routing updates.\n• DHCP assigns dynamic IP addresses automatically.\n• Always verify ping connectivity across router interfaces.',
        category: 'Study',
        tags: ['Networking', 'Exam'],
        checklist: [
          ChecklistItem(id: 'n1', text: 'Configure FastEthernet interfaces', isDone: true),
          ChecklistItem(id: 'n2', text: 'Test end-to-end ping', isDone: true),
        ],
        paperTemplate: PaperTemplate.lined,
        colorIndex: 1,
        isPinned: false,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(hours: 6)),
      ),
      NoteModel(
        id: 'welcome_3',
        title: 'Creative Project Ideas 💡',
        content:
            '1. Build a hybrid handwritten + typed notes app.\n2. Add pastel cards & glassmorphic toolbars.\n3. Export and organize notes with tags.',
        category: 'Ideas',
        tags: ['Creative', 'AppDesign'],
        colorIndex: 4,
        isPinned: false,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }
}

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';

class AppStateService extends ChangeNotifier {
  static const String _notesKey = 'hn_notes_v2';
  static const String _foldersKey = 'hn_folders_v2';
  static const String _themeKey = 'hn_theme_v2';
  static const String _userKey = 'hn_user_v2';
  static const String _emailKey = 'hn_email_v2';
  static const String _loggedInKey = 'hn_logged_in_v2';
  static const String _onboardedKey = 'hn_onboarded_v2';
  static const String _gridKey = 'hn_grid_v2';
  static const String _autoSaveKey = 'hn_autosave_v2';

  List<NoteItem> _notes = [];
  List<FolderModel> _folders = [];
  AppThemeOption _themeOption = AppThemeOption.light;
  String _userName = 'Sarah Khan';
  String _userEmail = 'sarah@gmail.com';
  bool _isLoggedIn = false;
  bool _hasSeenOnboarding = false;
  bool _isGridLayout = false;
  bool _isAutoSave = true;
  bool _isInitialized = false;

  List<NoteItem> get notes => _notes;
  List<NoteItem> get activeNotes =>
      _notes.where((n) => !n.isDeleted).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  List<NoteItem> get pinnedNotes =>
      activeNotes.where((n) => n.isPinned).toList();
  List<NoteItem> get favoriteNotes =>
      activeNotes.where((n) => n.isFavorite).toList();
  List<NoteItem> get trashedNotes =>
      _notes.where((n) => n.isDeleted).toList();

  List<FolderModel> get folders => _folders;
  AppThemeOption get themeOption => _themeOption;
  String get userName => _userName;
  String get userEmail => _userEmail;
  bool get isLoggedIn => _isLoggedIn;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get isGridLayout => _isGridLayout;
  bool get isAutoSave => _isAutoSave;
  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _hasSeenOnboarding = prefs.getBool(_onboardedKey) ?? false;
    _isLoggedIn = prefs.getBool(_loggedInKey) ?? false;
    _userName = prefs.getString(_userKey) ?? 'Sarah Khan';
    _userEmail = prefs.getString(_emailKey) ?? 'sarah@gmail.com';
    _isGridLayout = prefs.getBool(_gridKey) ?? false;
    _isAutoSave = prefs.getBool(_autoSaveKey) ?? true;

    final themeName = prefs.getString(_themeKey) ?? AppThemeOption.light.name;
    _themeOption = AppThemeOption.values.firstWhere(
          (e) => e.name == themeName,
      orElse: () => AppThemeOption.light,
    );

    final rawFolders = prefs.getString(_foldersKey);
    if (rawFolders == null || rawFolders.isEmpty) {
      _folders = _defaultFolders();
      await prefs.setString(_foldersKey, FolderModel.encodeList(_folders));
    } else {
      _folders = FolderModel.decodeList(rawFolders);
    }

    final rawNotes = prefs.getString(_notesKey);
    if (rawNotes == null || rawNotes.isEmpty) {
      _notes = _defaultNotes();
      await prefs.setString(_notesKey, NoteItem.encodeList(_notes));
    } else {
      _notes = NoteItem.decodeList(rawNotes);
    }

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_notesKey, NoteItem.encodeList(_notes));
  }

  Future<void> _saveFolders() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_foldersKey, FolderModel.encodeList(_folders));
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardedKey, true);
    notifyListeners();
  }

  Future<void> login({required String name, required String email}) async {
    _userName = name.isEmpty ? 'Sarah Khan' : name;
    _userEmail = email.isEmpty ? 'sarah@gmail.com' : email;
    _isLoggedIn = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, _userName);
    await prefs.setString(_emailKey, _userEmail);
    await prefs.setBool(_loggedInKey, true);
    notifyListeners();
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_loggedInKey, false);
    notifyListeners();
  }

  Future<void> setTheme(AppThemeOption option) async {
    _themeOption = option;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, option.name);
    notifyListeners();
  }

  Future<void> toggleGridLayout(bool val) async {
    _isGridLayout = val;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_gridKey, val);
    notifyListeners();
  }

  Future<void> toggleAutoSave(bool val) async {
    _isAutoSave = val;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoSaveKey, val);
    notifyListeners();
  }

  Future<void> addOrUpdateNote(NoteItem note) async {
    final idx = _notes.indexWhere((n) => n.id == note.id);
    if (idx >= 0) {
      _notes[idx] = note;
    } else {
      _notes.insert(0, note);
    }
    await _saveNotes();
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx >= 0) {
      _notes[idx].isFavorite = !_notes[idx].isFavorite;
      await _saveNotes();
      notifyListeners();
    }
  }

  Future<void> togglePin(String id) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx >= 0) {
      _notes[idx].isPinned = !_notes[idx].isPinned;
      await _saveNotes();
      notifyListeners();
    }
  }

  Future<void> moveToTrash(String id) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx >= 0) {
      _notes[idx].isDeleted = true;
      _notes[idx].deletedAt = DateTime.now();
      await _saveNotes();
      notifyListeners();
    }
  }

  Future<void> restoreFromTrash(String id) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx >= 0) {
      _notes[idx].isDeleted = false;
      _notes[idx].deletedAt = null;
      await _saveNotes();
      notifyListeners();
    }
  }

  Future<void> emptyTrash() async {
    _notes.removeWhere((n) => n.isDeleted);
    await _saveNotes();
    notifyListeners();
  }

  Future<void> createFolder(String name, int colorValue) async {
    _folders.add(
      FolderModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        colorValue: colorValue,
      ),
    );
    await _saveFolders();
    notifyListeners();
  }

  int countNotesInFolder(String folderName) {
    return activeNotes.where((n) => n.folderName == folderName).length;
  }

  List<FolderModel> _defaultFolders() => [
    FolderModel(id: 'f1', name: 'Study', colorValue: 0xFFFDCB6E),
    FolderModel(id: 'f2', name: 'Work', colorValue: 0xFF74B9FF),
    FolderModel(id: 'f3', name: 'Personal', colorValue: 0xFFA29BFE),
    FolderModel(id: 'f4', name: 'Travel', colorValue: 0xFFFF7675),
  ];

  List<NoteItem> _defaultNotes() {
    final now = DateTime.now();
    return [
      NoteItem(
        id: 'n1',
        title: 'Study Plan',
        content:
        'Complete by Friday:\n- Review Flutter CustomPainter\n- Practice State Management\n- Test Camera Document Scanner',
        folderName: 'Study',
        type: NoteType.text,
        accentColorValue: 0xFFFDCB6E,
        isPinned: true,
        isFavorite: true,
        updatedAt: now,
      ),
      NoteItem(
        id: 'n2',
        title: 'Project Ideas',
        content:
        'Build Handwritten Notes App with camera scanner, folders, favorites, and dark mode themes.',
        folderName: 'Work',
        type: NoteType.text,
        accentColorValue: 0xFF0984E3,
        isFavorite: true,
        updatedAt: now.subtract(const Duration(minutes: 45)),
      ),
      NoteItem(
        id: 'n3',
        title: 'Shopping List',
        content: '- Stylus Pen\n- Dotted Notebook\n- Coffee Beans\n- Sticky Notes',
        folderName: 'Personal',
        type: NoteType.text,
        accentColorValue: 0xFFE84393,
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      NoteItem(
        id: 'n4',
        title: 'Dream Big Sketch',
        content: 'Handwritten motivational calligraphy & heart doodle.',
        folderName: 'Study',
        type: NoteType.handwritten,
        accentColorValue: 0xFF6C5CE7,
        isFavorite: true,
        updatedAt: now.subtract(const Duration(hours: 5)),
        strokes: [
          DrawingStroke(
            points: [
              StrokePoint(40, 90),
              StrokePoint(75, 45),
              StrokePoint(110, 95),
              StrokePoint(150, 50),
              StrokePoint(190, 90),
            ],
            colorValue: 0xFF1E1E2C,
            strokeWidth: 3.5,
            tool: PenTool.pen,
          ),
        ],
      ),
      NoteItem(
        id: 'n5',
        title: 'Travel Plan',
        content:
        'Northern Areas Trip Checklist:\n1. Book hotel\n2. Pack camera & power bank',
        folderName: 'Travel',
        type: NoteType.text,
        accentColorValue: 0xFF00B894,
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      NoteItem(
        id: 'n6',
        title: 'Scanned Study Notes',
        content: '- Be Focused\n- Practice Regularly\n- Believe in Yourself',
        folderName: 'Study',
        type: NoteType.image,
        accentColorValue: 0xFF6C5CE7,
        isSampleScan: true,
        updatedAt: now.subtract(const Duration(days: 1, hours: 3)),
      ),
      NoteItem(
        id: 'n7',
        title: 'Old Note',
        content: 'Archived draft from last semester.',
        folderName: 'Study',
        type: NoteType.text,
        accentColorValue: 0xFF0984E3,
        isDeleted: true,
        deletedAt: now,
        updatedAt: now.subtract(const Duration(days: 3)),
      ),
      NoteItem(
        id: 'n8',
        title: 'Draft Note',
        content: 'Temporary rough notes.',
        folderName: 'Work',
        type: NoteType.text,
        accentColorValue: 0xFFE84393,
        isDeleted: true,
        deletedAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 4)),
      ),
    ];
  }
}

import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/app_state_service.dart';
import '../widgets/note_card.dart';
import 'note_editor_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final AppStateService appState;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.appState,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _isGridView = true;

  final List<String> _categories = [
    'All',
    'Handwritten',
    'Study',
    'Work',
    'Personal',
    'Travel',
  ];

  List<NoteItem> get _filteredNotes {
    final notes = widget.appState.activeNotes;

    return notes.where((note) {
      final category = _selectedCategory;

      final matchesCategory = category == 'All'
          ? true
          : category == 'Handwritten'
          ? note.type == NoteType.handwritten ||
          note.strokes.isNotEmpty
          : note.folderName.toLowerCase() ==
          category.toLowerCase();

      final query = _searchQuery.toLowerCase();

      final matchesQuery = query.isEmpty ||
          note.title.toLowerCase().contains(query) ||
          note.content.toLowerCase().contains(query) ||
          note.folderName.toLowerCase().contains(query);

      return matchesCategory && matchesQuery;
    }).toList()
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) {
          return a.isPinned ? -1 : 1;
        }
        return b.updatedAt.compareTo(a.updatedAt);
      });
  }

  Future<void> _openEditor({NoteItem? note}) async {
    await Navigator.push<NoteItem>(
      context,
      MaterialPageRoute(
        builder: (_) => NoteEditorScreen(
          appState: widget.appState,
          existingNote: note,
        ),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _togglePin(NoteItem note) async {
    await widget.appState.togglePin(note.id);
  }

  Future<void> _deleteNote(NoteItem note) async {
    await widget.appState.moveToTrash(note.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${note.title}" moved to Trash'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            widget.appState.restoreFromTrash(note.id);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, child) {
        final displayed = _filteredNotes;

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 14, 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary,
                              Theme.of(context).colorScheme.secondary,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.edit_note_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'InkFlow Notes',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                          ),
                          Text(
                            'Type & Handwrite Studio',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: _isGridView ? 'List View' : 'Grid View',
                        onPressed: () {
                          setState(() {
                            _isGridView = !_isGridView;
                          });
                        },
                        icon: Icon(
                          _isGridView
                              ? Icons.view_agenda_outlined
                              : Icons.grid_view_rounded,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Toggle Theme',
                        onPressed: widget.onToggleTheme,
                        icon: Icon(
                          widget.isDarkMode
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                        ),
                      ),
                    ],
                  ),
                ),

                // Search
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: 'Search notes...',
                      prefixIcon: Icon(Icons.search_rounded),
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),

                // Categories
                SizedBox(
                  height: 46,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (context, index) =>
                    const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = _categories[index];

                      return ChoiceChip(
                        label: Text(category),
                        selected: _selectedCategory == category,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = category;
                          });
                        },
                      );
                    },
                  ),
                ),

                const SizedBox(height: 8),

                // Notes
                Expanded(
                  child: displayed.isEmpty
                      ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.note_alt_outlined,
                          size: 64,
                          color: Colors.grey.withValues(alpha: 0.4),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No notes found',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Create a note to get started',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                      : _isGridView
                      ? GridView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      18, 6, 18, 100,
                    ),
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    itemCount: displayed.length,
                    itemBuilder: (context, index) {
                      final note = displayed[index];

                      return NoteCard(
                        note: note,
                        isDark: widget.isDarkMode,
                        onTap: () => _openEditor(note: note),
                        onPinToggle: () => _togglePin(note),
                        onDelete: () => _deleteNote(note),
                      );
                    },
                  )
                      : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      18, 6, 18, 100,
                    ),
                    itemCount: displayed.length,
                    separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final note = displayed[index];

                      return NoteCard(
                        note: note,
                        isDark: widget.isDarkMode,
                        onTap: () => _openEditor(note: note),
                        onPinToggle: () => _togglePin(note),
                        onDelete: () => _deleteNote(note),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          floatingActionButtonLocation:
          FloatingActionButtonLocation.centerFloat,

          floatingActionButton: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FilledButton.icon(
                  onPressed: () => _openEditor(),
                  icon: const Icon(Icons.keyboard_rounded, size: 20),
                  label: const Text('Type Note'),
                ),
                const SizedBox(width: 10),
                FilledButton.tonalIcon(
                  onPressed: () => _openEditor(),
                  icon: const Icon(Icons.draw_rounded, size: 20),
                  label: const Text('Handwrite'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

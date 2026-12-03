import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/app_models.dart';
import '../services/app_state_service.dart';
import 'favorites_trash_screens.dart';
import 'folders_screens.dart';
import 'handwriting_editor_screen.dart';
import 'note_editor_screen.dart';
import 'scanner_screen.dart';
import 'settings_info_screens.dart';

class MainShell extends StatefulWidget {
  final AppStateService appState;

  const MainShell({super.key, required this.appState});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;

  void _showCreateSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Create New',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF6C5CE7),
                child: Icon(Icons.edit_note_rounded, color: Colors.white),
              ),
              title: const Text('Typed Text Note'),
              subtitle: const Text('Rich formatting, checklists & tags'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NoteEditorScreen(appState: widget.appState),
                  ),
                );
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF00B894),
                child: Icon(Icons.draw_rounded, color: Colors.white),
              ),
              title: const Text('Handwritten Canvas Note'),
              subtitle: const Text('Freehand pen, highlighter & shapes'),
              onTap: () async {
                Navigator.pop(ctx);
                final strokes = await Navigator.push<List<DrawingStroke>>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const HandwritingEditorScreen(),
                  ),
                );
                if (strokes != null && strokes.isNotEmpty) {
                  await widget.appState.addOrUpdateNote(
                    NoteItem(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      title: 'Handwritten Sketch',
                      content: 'Created on Handwriting Canvas',
                      type: NoteType.handwritten,
                      updatedAt: DateTime.now(),
                      strokes: strokes,
                    ),
                  );
                }
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF0984E3),
                child: Icon(Icons.document_scanner_rounded, color: Colors.white),
              ),
              title: const Text('Scan Document'),
              subtitle: const Text('Capture notes using camera scanner'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ScannerScreen(appState: widget.appState),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        final screens = [
          HomeDashboardTab(
            appState: widget.appState,
            onSwitchTab: (i) => setState(() => _tabIndex = i),
          ),
          FoldersScreen(appState: widget.appState),
          AllNotesTab(appState: widget.appState),
          FavoritesScreen(appState: widget.appState),
          TrashScreen(appState: widget.appState),
        ];

        return Scaffold(
          body: screens[_tabIndex],
          bottomNavigationBar: BottomAppBar(
            height: 68,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(Icons.home_rounded, 'Home', 0),
                _navItem(Icons.folder_outlined, 'Folders', 1),
                GestureDetector(
                  onTap: _showCreateSheet,
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add_rounded, color: Colors.white),
                  ),
                ),
                _navItem(Icons.favorite_border_rounded, 'Favorites', 3),
                _navItem(Icons.delete_outline_rounded, 'Trash', 4),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _navItem(IconData icon, String label, int idx) {
    final active = _tabIndex == idx;
    final color =
    active ? Theme.of(context).colorScheme.primary : Colors.grey;

    return InkWell(
      onTap: () => setState(() => _tabIndex = idx),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class HomeDashboardTab extends StatefulWidget {
  final AppStateService appState;
  final ValueChanged<int> onSwitchTab;

  const HomeDashboardTab({
    super.key,
    required this.appState,
    required this.onSwitchTab,
  });

  @override
  State<HomeDashboardTab> createState() => _HomeDashboardTabState();
}

class _HomeDashboardTabState extends State<HomeDashboardTab> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final firstName = widget.appState.userName.split(' ').first;
    final pinned = widget.appState.pinnedNotes;
    final primary = Theme.of(context).colorScheme.primary;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, $firstName!',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Good to see you again',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SettingsScreen(appState: widget.appState),
                    ),
                  ),
                  icon: const CircleAvatar(
                    radius: 18,
                    child: Icon(Icons.person_outline_rounded, size: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: 'Search notes...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primary, primary.withOpacity(0.82)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Keep your ideas\norganized!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  NoteEditorScreen(appState: widget.appState),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Create Note ->',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.edit_note_rounded,
                    size: 64,
                    color: Colors.white70,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Quick Actions',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _quickAction(
                  icon: Icons.edit_square,
                  label: 'New Note',
                  color: const Color(0xFF6C5CE7),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          NoteEditorScreen(appState: widget.appState),
                    ),
                  ),
                ),
                _quickAction(
                  icon: Icons.document_scanner_rounded,
                  label: 'Scan',
                  color: const Color(0xFF00B894),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ScannerScreen(appState: widget.appState),
                    ),
                  ),
                ),
                _quickAction(
                  icon: Icons.folder_rounded,
                  label: 'Folders',
                  color: const Color(0xFFE17055),
                  onTap: () => widget.onSwitchTab(1),
                ),
                _quickAction(
                  icon: Icons.settings_rounded,
                  label: 'Settings',
                  color: const Color(0xFF0984E3),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SettingsScreen(appState: widget.appState),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Text(
                  'Pinned Notes',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => widget.onSwitchTab(2),
                  child: const Text('See all ->'),
                ),
              ],
            ),
            ...(_search.isEmpty
                ? pinned
                : widget.appState.activeNotes
                .where((n) => n.title
                .toLowerCase()
                .contains(_search.toLowerCase()))
                .toList())
                .map(
                  (note) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NoteEditorScreen(
                        appState: widget.appState,
                        existingNote: note,
                      ),
                    ),
                  ),
                  leading: CircleAvatar(
                    backgroundColor: note.accentColor.withOpacity(0.2),
                    child: Icon(Icons.note_rounded, color: note.accentColor),
                  ),
                  title: Text(
                    note.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    note.content,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withOpacity(0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class AllNotesTab extends StatefulWidget {
  final AppStateService appState;

  const AllNotesTab({super.key, required this.appState});

  @override
  State<AllNotesTab> createState() => _AllNotesTabState();
}

class _AllNotesTabState extends State<AllNotesTab> {
  String _filter = 'All';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filters = ['All', 'Text', 'Handwritten', 'Images'];
    final notes = widget.appState.activeNotes.where((n) {
      final matchesFilter = _filter == 'All'
          ? true
          : _filter == 'Text'
          ? n.type == NoteType.text
          : _filter == 'Handwritten'
          ? n.type == NoteType.handwritten
          : n.type == NoteType.image;
      final matchesQuery = _query.isEmpty ||
          n.title.toLowerCase().contains(_query.toLowerCase()) ||
          n.content.toLowerCase().contains(_query.toLowerCase());
      return matchesFilter && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('All Notes')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          children: [
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search notes...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final f = filters[i];
                  return ChoiceChip(
                    label: Text(f),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                itemCount: notes.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final note = notes[i];
                  return Dismissible(
                    key: Key(note.id),
                    onDismissed: (_) => widget.appState.moveToTrash(note.id),
                    child: ListTile(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NoteEditorScreen(
                            appState: widget.appState,
                            existingNote: note,
                          ),
                        ),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      tileColor: Theme.of(context).colorScheme.surface,
                      leading: CircleAvatar(
                        backgroundColor: note.accentColor.withOpacity(0.16),
                        child: Icon(
                          note.type == NoteType.handwritten
                              ? Icons.draw_rounded
                              : note.type == NoteType.image
                              ? Icons.image_outlined
                              : Icons.description_outlined,
                          color: note.accentColor,
                        ),
                      ),
                      title: Text(
                        note.title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        DateFormat('MMM d - h:mm a').format(note.updatedAt),
                      ),
                      trailing: IconButton(
                        icon: Icon(
                          note.isFavorite
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: note.isFavorite ? Colors.amber : Colors.grey,
                        ),
                        onPressed: () =>
                            widget.appState.toggleFavorite(note.id),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
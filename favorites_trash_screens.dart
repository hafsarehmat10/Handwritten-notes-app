import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/app_state_service.dart';
import 'note_editor_screen.dart';

class FavoritesScreen extends StatelessWidget {
  final AppStateService appState;

  const FavoritesScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final favs = appState.favoriteNotes;

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: favs.isEmpty
          ? const Center(child: Text('No favorite notes yet'))
          : ListView.separated(
              padding: const EdgeInsets.all(18),
              itemCount: favs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final note = favs[i];
                return ListTile(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NoteEditorScreen(
                        appState: appState,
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
                    child: Icon(Icons.note_alt_outlined, color: note.accentColor),
                  ),
                  title: Text(
                    note.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    DateFormat('MMM d, h:mm a').format(note.updatedAt),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite_rounded, color: Colors.pink),
                    onPressed: () => appState.toggleFavorite(note.id),
                  ),
                );
              },
            ),
    );
  }
}

class TrashScreen extends StatelessWidget {
  final AppStateService appState;

  const TrashScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final trashed = appState.trashedNotes;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Trash'),
            Text(
              '${trashed.length} items',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          if (trashed.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_forever_outlined),
              onPressed: () => appState.emptyTrash(),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Expanded(
              child: trashed.isEmpty
                  ? const Center(child: Text('Trash is empty'))
                  : ListView.separated(
                      itemCount: trashed.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final note = trashed[i];
                        return ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          tileColor: Theme.of(context).colorScheme.surface,
                          leading: CircleAvatar(
                            backgroundColor:
                                note.accentColor.withOpacity(0.16),
                            child: Icon(
                              Icons.description_outlined,
                              color: note.accentColor,
                            ),
                          ),
                          title: Text(
                            note.title,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: const Text('Deleted recently'),
                          trailing: TextButton(
                            onPressed: () =>
                                appState.restoreFromTrash(note.id),
                            child: const Text(
                              'Restore',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (trashed.isNotEmpty)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () => appState.emptyTrash(),
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Empty Trash'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

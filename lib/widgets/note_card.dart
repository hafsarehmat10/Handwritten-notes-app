
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_models.dart';

class NoteCard extends StatelessWidget {
  final NoteItem note;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onPinToggle;
  final VoidCallback onDelete;

  const NoteCard({
    super.key,
    required this.note,
    required this.isDark,
    required this.onTap,
    required this.onPinToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final accent = note.accentColor;

    final cardColor = isDark
        ? Color.alphaBlend(
      accent.withValues(alpha: 0.13),
      const Color(0xFF222638),
    )
        : Color.alphaBlend(
      accent.withValues(alpha: 0.13),
      Colors.white,
    );

    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    final hasDrawing =
        note.type == NoteType.handwritten || note.strokes.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: isDark ? 0.20 : 0.04,
              ),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    note.folderName,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : accent,
                    ),
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: onPinToggle,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      note.isPinned
                          ? Icons.push_pin
                          : Icons.push_pin_outlined,
                      size: 18,
                      color: note.isPinned ? accent : Colors.grey,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                InkWell(
                  onTap: onDelete,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              note.title.isEmpty ? 'Untitled Note' : note.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),

            const SizedBox(height: 7),

            if (note.content.isNotEmpty)
              Text(
                note.content,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),

            if (hasDrawing) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.draw_rounded,
                      color: accent,
                      size: 19,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Handwritten content',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (note.type == NoteType.image) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.document_scanner_outlined,
                    color: accent,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Scanned note',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],

            const Spacer(),

            Row(
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: 13,
                  color: Colors.grey.shade500,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    DateFormat('MMM d, h:mm a').format(note.updatedAt),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (note.isFavorite)
                  Icon(
                    Icons.favorite_rounded,
                    size: 15,
                    color: Colors.pink.shade400,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

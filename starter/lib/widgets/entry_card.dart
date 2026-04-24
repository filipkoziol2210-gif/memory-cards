import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';
import 'dart:io';


class EntryCard extends StatelessWidget {
  final Entry entry;
  final Color backgroundColor;
  final VoidCallback onToggleFav;
  final Function(Rect? rect) onShare;

  const EntryCard({
    super.key,
    required this.entry,
    required this.backgroundColor,
    required this.onToggleFav,
    required this.onShare,
  });

  // Refined tag color logic to use theme-friendly colors if possible
  Color _tagColor(String tag) {
    const colors = {
      'Travel': Colors.blue,
      'Food': Colors.orange,
      'Erasmus': Colors.purple,
      'Ideas': Colors.green,
      'Culture': Colors.red,
      'Other': Colors.grey,
    };
    return colors[tag] ?? Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    final dateString = DateFormat('dd MMM yyyy').format(entry.date);
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 4,
      // Reduced slightly for a cleaner Material 3 look
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      color: backgroundColor,
      child: IntrinsicHeight(
        child: Row(
          // Changed to Row to allow a vertical accent bar
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Side Accent Bar using theme primary color
            Container(width: 5, color: colorScheme.primary),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (entry.imagePath != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(entry.imagePath!),
                              height: 60, // Adjusted size for better card fit
                              width: 60,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                  fontSize: 18,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Text(
                                dateString,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),

                        IconButton(
                          onPressed: onToggleFav,
                          icon: Icon(
                            entry.isFav ? Icons.star : Icons.star_border,
                            color: entry.isFav ? Colors.amber : Colors.grey,
                            size: 24,
                          ),
                        ),
                        Builder(
                          builder: (iconContext) {
                            return IconButton(
                              onPressed: () {
                                print('DEBUG: Kliknięto przycisk udostępniania w EntryCard');
                                final RenderBox? box = iconContext.findRenderObject() as RenderBox?;
                                final rect = box != null ? box.localToGlobal(Offset.zero) & box.size : null;
                                print('DEBUG: Wygenerowany Rect: $rect');
                                onShare(rect);
                              },
                              icon: const Icon(Icons.share, color: Colors.grey),
                            );
                          },
                        ),
                      ],
                    ),

                    const Divider(height: 24, thickness: 0.5),

                    Text(
                      entry.text,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        height: 1.4,
                        color: colorScheme.onSurface,
                      ),
                    ),

                    if (entry.tags.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: entry.tags.map((tag) {
                          final color = _tagColor(tag);
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: color.withOpacity(0.5)),
                            ),
                            child: Text(
                              tag,
                              style: TextStyle(
                                color: color,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

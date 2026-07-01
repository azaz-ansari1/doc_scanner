import 'package:flutter/material.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/models/document.dart';

/// List tile for displaying a document in list view.
class DocumentListTile extends StatelessWidget {
  const DocumentListTile({
    super.key,
    required this.document,
    this.isSelected = false,
    this.isSelectionActive = false,
    this.onTap,
    this.onLongPress,
    this.onFavoriteToggle,
    this.onMoreTap,
  });

  final Document document;
  final bool isSelected;
  final bool isSelectionActive;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onMoreTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: isSelectionActive
          ? Icon(
              isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
            )
          : Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.description_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
      title: Text(
        document.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        '${document.pageCount} page${document.pageCount == 1 ? '' : 's'} · ${document.fileSizeFormatted}',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
      ),
      trailing: isSelectionActive
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    document.favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: document.favorite ? Colors.red : colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                  onPressed: onFavoriteToggle,
                  padding: EdgeInsets.zero,
                ),
                IconButton(
                  icon: Icon(Icons.more_vert_rounded, size: 20, color: colorScheme.onSurfaceVariant),
                  onPressed: onMoreTap,
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
      onTap: onTap,
      onLongPress: onLongPress,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    );
  }
}

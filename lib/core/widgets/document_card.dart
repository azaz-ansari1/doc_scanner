import 'package:flutter/material.dart';
import '../config/theme/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_radius.dart';

/// Card widget for displaying a document in a list or grid.
/// Shows thumbnail, title, metadata, and optional actions.
class DocumentCard extends StatelessWidget {
  const DocumentCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.thumbnailPath,
    this.pageCount,
    this.fileSize,
    this.isFavorite = false,
    this.onTap,
    this.onLongPress,
    this.onMoreTap,
    this.onFavoriteTap,
  });

  final String title;
  final String subtitle;
  final String? thumbnailPath;
  final int? pageCount;
  final String? fileSize;
  final bool isFavorite;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onMoreTap;
  final VoidCallback? onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              // Thumbnail
              Container(
                width: 56,
                height: 72,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.small),
                ),
                child: thumbnailPath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.small),
                        child: Image.asset(
                          thumbnailPath!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _PlaceholderIcon(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : _PlaceholderIcon(color: colorScheme.onSurfaceVariant),
              ),

              const SizedBox(width: AppSpacing.lg),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (pageCount != null || fileSize != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          if (pageCount != null) ...[
                            Icon(
                              Icons.description_outlined,
                              size: 14,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              '$pageCount page${pageCount == 1 ? '' : 's'}',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                          if (pageCount != null && fileSize != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: Text(
                                '·',
                                style: TextStyle(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          if (fileSize != null)
                            Text(
                              fileSize!,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // Actions
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onFavoriteTap != null)
                    IconButton(
                      icon: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFavorite ? AppColors.error : null,
                        size: 20,
                      ),
                      onPressed: onFavoriteTap,
                      tooltip: isFavorite
                          ? 'Remove from favorites'
                          : 'Favorite',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                    ),
                  if (onMoreTap != null)
                    IconButton(
                      icon: const Icon(Icons.more_vert_rounded, size: 20),
                      onPressed: onMoreTap,
                      tooltip: 'More options',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Placeholder icon shown when no thumbnail is available.
class _PlaceholderIcon extends StatelessWidget {
  const _PlaceholderIcon({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.picture_as_pdf_rounded, color: color, size: 28);
  }
}

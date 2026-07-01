import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/config/router/route_names.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/document_card.dart';
import '../providers/document_provider.dart';

/// Screen showing only favorited documents.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoriteDocumentsProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Favorites (${favorites.length})'),
      ),
      body: favorites.isEmpty
          ? const EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'No Favorites',
              description:
                  'Mark documents as favorites for quick access.',
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              itemCount: favorites.length,
              separatorBuilder: (_, __) => const SizedBox(
                height: AppSpacing.xs,
              ),
              itemBuilder: (context, index) {
                final doc = favorites[index];
                return DocumentCard(
                  title: doc.title,
                  subtitle:
                      '${doc.pageCount} page${doc.pageCount == 1 ? '' : 's'}',
                  fileSize: doc.fileSizeFormatted,
                  isFavorite: true,
                  onTap: () {
                    context.push(
                      '${RouteNames.viewer}?path=${Uri.encodeComponent(doc.filePath)}&title=${Uri.encodeComponent(doc.title)}',
                    );
                  },
                  onFavoriteTap: () {
                    ref
                        .read(documentProvider.notifier)
                        .toggleFavorite(doc.id);
                  },
                  onMoreTap: () => _showDocumentOptions(context, ref, doc),
                );
              },
            ),
    );
  }

  void _showDocumentOptions(
      BuildContext context, WidgetRef ref, dynamic doc) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.open_in_new_rounded),
              title: const Text('Open'),
              onTap: () {
                Navigator.pop(ctx);
                context.push(
                  '${RouteNames.viewer}?path=${Uri.encodeComponent(doc.filePath)}&title=${Uri.encodeComponent(doc.title)}',
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_rounded),
              title: const Text('Rename'),
              onTap: () {
                Navigator.pop(ctx);
                _showRenameDialog(context, ref, doc.id, doc.title);
              },
            ),
            ListTile(
              leading: const Icon(Icons.star_outline_rounded),
              title: const Text('Remove from Favorites'),
              onTap: () {
                Navigator.pop(ctx);
                ref.read(documentProvider.notifier).toggleFavorite(doc.id);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.delete_rounded,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                'Delete',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
              onTap: () {
                Navigator.pop(ctx);
                ref.read(documentProvider.notifier).deleteDocument(doc.id);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showRenameDialog(
      BuildContext context, WidgetRef ref, String id, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Document Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref
                  .read(documentProvider.notifier)
                  .renameDocument(id, controller.text);
            },
            child: const Text('Rename'),
          ),
        ],
      ),
    );
  }
}

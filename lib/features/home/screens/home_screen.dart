import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/config/router/route_names.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/document_card.dart';
import '../../../core/widgets/folder_card.dart';
import '../../documents/providers/document_provider.dart';
import '../../documents/providers/folder_provider.dart';
import '../../scanner/providers/qr_provider.dart';

/// Home screen showing recent documents, folders, and quick actions.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documents = ref.watch(documentProvider);
    final folders = ref.watch(folderProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Doc Scanner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () => context.push(RouteNames.search),
            tooltip: 'Search',
          ),
        ],
      ),
      body: documents.isEmpty && folders.isEmpty
          ? EmptyState(
              icon: Icons.document_scanner_rounded,
              title: 'No Documents Yet',
              description:
                  'Tap the scanner button to start scanning your first document.',
              actionLabel: 'Start Scanning',
              onAction: () => context.go(RouteNames.scanner),
            )
          : RefreshIndicator(
              onRefresh: () async {
                ref.read(documentProvider.notifier).loadDocuments();
                ref.read(folderProvider.notifier).loadFolders();
              },
              child: CustomScrollView(
                slivers: [
                  // Storage overview card
                  SliverToBoxAdapter(
                    child: _StorageCard(
                      documentCount: documents.length,
                      storageUsed: ref.read(documentProvider.notifier).totalStorageUsed,
                    ),
                  ),

                  // Quick actions
                  SliverToBoxAdapter(
                    child: _QuickActions(
                      onScan: () => context.go(RouteNames.scanner),
                      onImport: () => context.go(RouteNames.scanner),
                      onQRScan: () => context.push(RouteNames.qrScanner),
                    ),
                  ),

                  // Folders section
                  if (folders.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: _SectionHeader(
                        title: 'Folders',
                        count: folders.length,
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 80,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          itemCount: folders.length,
                          itemBuilder: (context, index) {
                            final folder = folders[index];
                            return Padding(
                              padding: const EdgeInsets.only(
                                right: AppSpacing.sm,
                              ),
                              child: FolderCard(
                                name: folder.name,
                                documentCount: 0,
                                color: folder.folderColor,
                                onTap: () {
                                  context.push(
                                    '${RouteNames.documents}?folderId=${folder.id}',
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],

                  // Favorites section
                  if (documents.any((doc) => doc.favorite)) ...[
                    SliverToBoxAdapter(
                      child: _SectionHeader(
                        title: 'Favorites',
                        count: documents.where((doc) => doc.favorite).length,
                        onViewAll: () => context.push(RouteNames.favorites),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      sliver: SliverList.separated(
                        itemCount: documents
                                .where((doc) => doc.favorite)
                                .length
                            .clamp(0, 3),
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.xs),
                        itemBuilder: (context, index) {
                          final favDocs = documents
                              .where((doc) => doc.favorite)
                              .toList();
                          final doc = favDocs[index];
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
                            onMoreTap: () {
                              _showDocumentOptions(context, ref, doc.id);
                            },
                          );
                        },
                      ),
                    ),
                  ],

                  // Recent documents section
                  if (documents.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: _SectionHeader(
                        title: 'Recent Documents',
                        count: documents.length,
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      sliver: SliverList.separated(
                        itemCount: documents.length > 10
                            ? 10
                            : documents.length,
                        separatorBuilder: (_, __) => const SizedBox(
                          height: AppSpacing.xs,
                        ),
                        itemBuilder: (context, index) {
                          final doc = documents[index];
                          return DocumentCard(
                            title: doc.title,
                            subtitle: '${doc.pageCount} page${doc.pageCount == 1 ? '' : 's'}',
                            fileSize: doc.fileSizeFormatted,
                            isFavorite: doc.favorite,
                            onTap: () {
                              context.push(
                                '${RouteNames.viewer}?path=${Uri.encodeComponent(doc.filePath)}&title=${Uri.encodeComponent(doc.title)}',
                              );
                            },
                            onFavoriteTap: () {
                              ref.read(documentProvider.notifier)
                                  .toggleFavorite(doc.id);
                            },
                            onMoreTap: () {
                              _showDocumentOptions(context, ref, doc.id);
                            },
                          );
                        },
                      ),
                    ),
                  ],

                  // Bottom spacing
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.xxxl),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go(RouteNames.scanner),
        tooltip: 'Scan Document',
        child: const Icon(Icons.document_scanner_rounded),
      ),
    );
  }

  void _showDocumentOptions(BuildContext context, WidgetRef ref, String docId) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_rounded),
              title: const Text('Rename'),
              onTap: () {
                Navigator.pop(ctx);
                _showRenameDialog(context, ref, docId);
              },
            ),
            ListTile(
              leading: const Icon(Icons.folder_rounded),
              title: const Text('Move to Folder'),
              onTap: () {
                Navigator.pop(ctx);
                _showMoveToFolderDialog(context, ref, docId);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_rounded),
              title: const Text('Share'),
              onTap: () {
                Navigator.pop(ctx);
                final docs = ref.read(documentProvider);
                final doc = docs.firstWhere((d) => d.id == docId);
                Share.shareXFiles([XFile(doc.filePath)], text: doc.title);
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
                ref.read(documentProvider.notifier).deleteDocument(docId);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showRenameDialog(BuildContext context, WidgetRef ref, String docId) {
    final docs = ref.read(documentProvider);
    final doc = docs.firstWhere((d) => d.id == docId);
    final controller = TextEditingController(text: doc.title);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename'),
        content: TextField(controller: controller, autofocus: true),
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
                  .renameDocument(docId, controller.text);
            },
            child: const Text('Rename'),
          ),
        ],
      ),
    );
  }

  void _showMoveToFolderDialog(
    BuildContext context,
    WidgetRef ref,
    String docId,
  ) {
    final folders = ref.read(folderProvider);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Move to Folder'),
        content: folders.isEmpty
            ? const Text('No folders available. Create a folder first.')
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: folders.length,
                  itemBuilder: (_, index) {
                    final folder = folders[index];
                    return ListTile(
                      leading: Icon(
                        Icons.folder_rounded,
                        color: folder.folderColor,
                      ),
                      title: Text(folder.name),
                      onTap: () {
                        Navigator.pop(ctx);
                        ref
                            .read(documentProvider.notifier)
                            .moveToFolder(docId, folder.id);
                      },
                    );
                  },
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}

/// Storage overview card showing document count and space used.
class _StorageCard extends StatelessWidget {
  const _StorageCard({
    required this.documentCount,
    required this.storageUsed,
  });

  final int documentCount;
  final int storageUsed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withAlpha(30),
                  borderRadius: BorderRadius.circular(AppSpacing.md),
                ),
                child: Icon(
                  Icons.description_rounded,
                  color: colorScheme.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$documentCount Document${documentCount == 1 ? '' : 's'}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      _formatBytes(storageUsed),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// Quick action buttons for scanning, importing, and QR scanning.
class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onScan,
    required this.onImport,
    required this.onQRScan,
  });

  final VoidCallback onScan;
  final VoidCallback onImport;
  final VoidCallback onQRScan;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          Expanded(
            child: FilledButton.tonalIcon(
              onPressed: onScan,
              icon: const Icon(Icons.camera_alt_rounded),
              label: const Text('Scan'),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: FilledButton.tonalIcon(
              onPressed: onImport,
              icon: const Icon(Icons.photo_library_rounded),
              label: const Text('Import'),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: FilledButton.tonalIcon(
              onPressed: onQRScan,
              icon: const Icon(Icons.qr_code_scanner_rounded),
              label: const Text('QR Scan'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Section header with title, optional count, and optional "View All" link.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.count,
    this.onViewAll,
  });

  final String title;
  final int? count;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          if (count != null) ...[
            const SizedBox(width: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withAlpha(30),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ),
          ],
          const Spacer(),
          if (onViewAll != null)
            TextButton(
              onPressed: onViewAll,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 0,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'View All',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ),
        ],
      ),
    );
  }
}

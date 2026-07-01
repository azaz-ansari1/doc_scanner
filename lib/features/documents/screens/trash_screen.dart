import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/config/router/route_names.dart';
import '../../../core/widgets/empty_state.dart';
import '../providers/document_provider.dart';

/// Screen showing soft-deleted documents with restore/permanent delete.
class TrashScreen extends ConsumerStatefulWidget {
  const TrashScreen({super.key});

  @override
  ConsumerState<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends ConsumerState<TrashScreen> {
  bool _isSelectionMode = false;
  final Set<String> _selectedIds = {};

  @override
  Widget build(BuildContext context) {
    final documents = ref.watch(documentProvider);
    final deletedDocs =
        documents.where((doc) => doc.isDeleted).toList();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: _isSelectionMode
          ? _buildSelectionAppBar()
          : AppBar(
              title: Text('Trash (${deletedDocs.length})'),
              actions: [
                if (deletedDocs.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.delete_sweep_rounded),
                    onPressed: () => _confirmEmptyTrash(context),
                    tooltip: 'Empty Trash',
                  ),
              ],
            ),
      body: deletedDocs.isEmpty
          ? const EmptyState(
              icon: Icons.delete_outline_rounded,
              title: 'Trash is Empty',
              description:
                  'Deleted documents will appear here for 30 days before being permanently removed.',
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              itemCount: deletedDocs.length,
              separatorBuilder: (_, __) => const Divider(
                height: 1,
                indent: 56,
              ),
              itemBuilder: (context, index) {
                final doc = deletedDocs[index];
                return _TrashTile(
                  document: doc,
                  isSelected: _selectedIds.contains(doc.id),
                  isSelectionActive: _isSelectionMode,
                  onTap: () => _onTap(doc),
                  onLongPress: () => _onLongPress(doc),
                  onRestore: () => _restore(doc.id),
                  onPermanentDelete: () =>
                      _confirmPermanentDelete(context, doc.id),
                );
              },
            ),
    );
  }

  PreferredSizeWidget _buildSelectionAppBar() {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.close_rounded),
        onPressed: _clearSelection,
      ),
      title: Text('${_selectedIds.length} selected'),
      actions: [
        IconButton(
          icon: const Icon(Icons.restore_rounded),
          onPressed:
              _selectedIds.isNotEmpty ? _restoreSelected : null,
          tooltip: 'Restore Selected',
        ),
        IconButton(
          icon: Icon(
            Icons.delete_forever_rounded,
            color: Theme.of(context).colorScheme.error,
          ),
          onPressed:
              _selectedIds.isNotEmpty ? _deleteSelectedPermanently : null,
          tooltip: 'Delete Permanently',
        ),
      ],
    );
  }

  void _onTap(dynamic doc) {
    if (_isSelectionMode) {
      setState(() {
        if (_selectedIds.contains(doc.id)) {
          _selectedIds.remove(doc.id);
          if (_selectedIds.isEmpty) _isSelectionMode = false;
        } else {
          _selectedIds.add(doc.id);
        }
      });
    } else {
      _showDocumentOptions(doc);
    }
  }

  void _onLongPress(dynamic doc) {
    if (!_isSelectionMode) {
      setState(() {
        _isSelectionMode = true;
        _selectedIds.add(doc.id);
      });
    }
  }

  void _clearSelection() {
    setState(() {
      _isSelectionMode = false;
      _selectedIds.clear();
    });
  }

  void _restoreSelected() {
    for (final id in _selectedIds) {
      ref.read(documentProvider.notifier).restoreDocument(id);
    }
    _clearSelection();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Restored ${_selectedIds.length} document(s)'),
      ),
    );
  }

  void _deleteSelectedPermanently() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Permanently'),
        content: Text(
          'Permanently delete ${_selectedIds.length} document(s)? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              for (final id in _selectedIds) {
                ref
                    .read(documentProvider.notifier)
                    .permanentDeleteDocument(id);
              }
              _clearSelection();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _restore(String id) {
    ref.read(documentProvider.notifier).restoreDocument(id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Document restored')),
    );
  }

  void _confirmPermanentDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Permanently'),
        content: const Text(
          'This document will be permanently deleted. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ref
                  .read(documentProvider.notifier)
                  .permanentDeleteDocument(id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _confirmEmptyTrash(BuildContext context) {
    final deletedDocs = ref
        .read(documentProvider)
        .where((doc) => doc.isDeleted)
        .toList();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Empty Trash'),
        content: Text(
          'Permanently delete all ${deletedDocs.length} document(s)? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              for (final doc in deletedDocs) {
                ref
                    .read(documentProvider.notifier)
                    .permanentDeleteDocument(doc.id);
              }
            },
            child: const Text('Empty Trash'),
          ),
        ],
      ),
    );
  }

  void _showDocumentOptions(dynamic doc) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.restore_rounded),
              title: const Text('Restore'),
              onTap: () {
                Navigator.pop(ctx);
                _restore(doc.id);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.delete_forever_rounded,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                'Delete Permanently',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _confirmPermanentDelete(context, doc.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Individual trash item tile.
class _TrashTile extends StatelessWidget {
  const _TrashTile({
    required this.document,
    required this.isSelected,
    required this.isSelectionActive,
    required this.onTap,
    required this.onLongPress,
    required this.onRestore,
    required this.onPermanentDelete,
  });

  final dynamic document;
  final bool isSelected;
  final bool isSelectionActive;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onRestore;
  final VoidCallback onPermanentDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final daysLeft = 30 -
        DateTime.now()
            .difference(document.updatedAt)
            .inDays;

    return ListTile(
      leading: isSelectionActive
          ? Checkbox(
              value: isSelected,
              onChanged: (_) => onTap(),
            )
          : Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colorScheme.errorContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.description_rounded,
                color: colorScheme.error,
                size: 22,
              ),
            ),
      title: Text(
        document.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          decoration: TextDecoration.lineThrough,
          color: colorScheme.onSurface.withOpacity(0.6),
        ),
      ),
      subtitle: Text(
        daysLeft > 0 ? 'Deletes in $daysLeft days' : 'Expired',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: daysLeft <= 7
                  ? colorScheme.error
                  : colorScheme.onSurfaceVariant,
            ),
      ),
      trailing: isSelectionActive
          ? null
          : PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'restore':
                    onRestore();
                  case 'delete':
                    onPermanentDelete();
                }
              },
              itemBuilder: (ctx) => [
                const PopupMenuItem(
                  value: 'restore',
                  child: Row(
                    children: [
                      Icon(Icons.restore_rounded, size: 20),
                      SizedBox(width: 8),
                      Text('Restore'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_forever_rounded, size: 20),
                      SizedBox(width: 8),
                      Text('Delete Permanently'),
                    ],
                  ),
                ),
              ],
            ),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

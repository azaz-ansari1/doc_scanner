import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_spacing.dart';
import '../../folders/providers/folder_provider.dart' as folder_colors;
import '../../../core/config/router/route_names.dart';
import '../../../core/models/folder.dart';
import '../../../core/widgets/empty_state.dart';
import '../providers/document_provider.dart';
import '../providers/folder_provider.dart';
import '../widgets/document_list_tile.dart';
import '../widgets/document_grid_tile.dart';

/// Documents screen with list/grid toggle, sort, search, bulk actions.
class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  int _selectedTab = 0; // 0 = Documents, 1 = Folders
  bool _isGridView = false;
  bool _isSelectionMode = false;
  Set<String> _selectedIds = {};
  String _sortBy = 'date'; // 'date', 'name', 'size'
  String _sortOrder = 'desc'; // 'asc', 'desc'
  String? _selectedFolderId;

  @override
  Widget build(BuildContext context) {
    final documents = ref.watch(documentProvider);
    final folders = ref.watch(folderProvider);
    final colorScheme = Theme.of(context).colorScheme;

    // Handle initial folderId from route query parameter
    final extra = GoRouterState.of(context).uri.queryParameters['folderId'];
    if (extra != null && _selectedFolderId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _selectedFolderId = extra;
            _selectedTab = 0;
          });
        }
      });
    }

    final displayedDocuments = _selectedFolderId != null
        ? documents.where((doc) => doc.folderId == _selectedFolderId).toList()
        : documents;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _isSelectionMode
          ? _buildSelectionAppBar(displayedDocuments.length)
          : AppBar(
              title: _selectedFolderId != null
                  ? Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_rounded),
                          onPressed: () => setState(() {
                            _selectedFolderId = null;
                          }),
                        ),
                        Text(
                          folders
                              .firstWhere(
                                (f) => f.id == _selectedFolderId,
                                orElse: () => Folder(
                                  id: '',
                                  name: 'Folder',
                                  createdAt: DateTime.now(),
                                ),
                              )
                              .name,
                        ),
                      ],
                    )
                  : const Text('Documents'),
              actions: [
                // View toggle
                IconButton(
                  icon: Icon(_isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded),
                  onPressed: () => setState(() => _isGridView = !_isGridView),
                  tooltip: _isGridView ? 'List View' : 'Grid View',
                ),
                // Sort menu
                PopupMenuButton<String>(
                  icon: const Icon(Icons.sort_rounded),
                  onSelected: (value) {
                    if (value == 'asc' || value == 'desc') {
                      setState(() => _sortOrder = value);
                    } else {
                      setState(() => _sortBy = value);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'date',
                      child: Text('Sort by Date'),
                    ),
                    const PopupMenuItem(
                      value: 'name',
                      child: Text('Sort by Name'),
                    ),
                    const PopupMenuItem(
                      value: 'size',
                      child: Text('Sort by Size'),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem(
                      value: 'asc',
                      child: Text('Ascending'),
                    ),
                    const PopupMenuItem(
                      value: 'desc',
                      child: Text('Descending'),
                    ),
                  ],
                ),
              ],
              bottom: _selectedFolderId == null
                  ? TabBar(
                      onTap: (index) => setState(() => _selectedTab = index),
                      tabs: [
                        Tab(text: 'Documents (${documents.length})'),
                        Tab(text: 'Folders (${folders.length})'),
                      ],
                    )
                  : null,
            ),
      body: _selectedTab == 0
          ? _buildDocumentsBody(displayedDocuments)
          : _buildFoldersBody(folders, colorScheme),
      floatingActionButton: _isSelectionMode
          ? null
          : FloatingActionButton(
              onPressed: () => context.go(RouteNames.scanner),
              tooltip: 'Scan Document',
              child: const Icon(Icons.document_scanner_rounded),
            ),
    );
  }

  PreferredSizeWidget _buildSelectionAppBar(int totalCount) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.close_rounded),
        onPressed: _clearSelection,
      ),
      title: Text('${_selectedIds.length} selected'),
      actions: [
        IconButton(
          icon: Icon(
            _selectedIds.length == totalCount
                ? Icons.deselect_rounded
                : Icons.select_all_rounded,
          ),
          onPressed: () => _toggleSelectAll(totalCount),
          tooltip: _selectedIds.length == totalCount ? 'Deselect All' : 'Select All',
        ),
        IconButton(
          icon: const Icon(Icons.delete_rounded),
          onPressed: _selectedIds.isNotEmpty ? _deleteSelected : null,
          tooltip: 'Delete Selected',
        ),
        IconButton(
          icon: const Icon(Icons.share_rounded),
          onPressed: _selectedIds.isNotEmpty ? _shareSelected : null,
          tooltip: 'Share Selected',
        ),
      ],
    );
  }

  Widget _buildDocumentsBody(List documents) {
    if (documents.isEmpty) {
      return const EmptyState(
        icon: Icons.description_rounded,
        title: 'No Documents',
        description: 'Your scanned documents will appear here.',
      );
    }

    final sorted = _sortDocuments(documents);

    if (_isGridView) {
      return GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.75,
          mainAxisSpacing: AppSpacing.sm,
          crossAxisSpacing: AppSpacing.sm,
        ),
        itemCount: sorted.length,
        itemBuilder: (context, index) {
          final doc = sorted[index];
          return DocumentGridTile(
            document: doc,
            isSelected: _selectedIds.contains(doc.id),
            isSelectionActive: _isSelectionMode,
            onTap: () => _onDocumentTap(doc),
            onLongPress: () => _onDocumentLongPress(doc),
          );
        },
      );
    }

    return ListView.separated(
      itemCount: sorted.length,
      separatorBuilder: (_, __) => const Divider(height: 1, indent: 56),
      itemBuilder: (context, index) {
        final doc = sorted[index];
        return DocumentListTile(
          document: doc,
          isSelected: _selectedIds.contains(doc.id),
          isSelectionActive: _isSelectionMode,
          onTap: () => _onDocumentTap(doc),
          onLongPress: () => _onDocumentLongPress(doc),
          onFavoriteToggle: () {
            ref.read(documentProvider.notifier).toggleFavorite(doc.id);
          },
          onMoreTap: () => _showDocumentMenu(doc),
        );
      },
    );
  }

  Widget _buildFoldersBody(List folders, ColorScheme colorScheme) {
    if (folders.isEmpty) {
      return EmptyState(
        icon: Icons.folder_rounded,
        title: 'No Folders',
        description: 'Create folders to organize your documents.',
        actionLabel: 'Create Folder',
        onAction: _showCreateFolderDialog,
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _showCreateFolderDialog,
              icon: const Icon(Icons.create_new_folder_rounded),
              label: const Text('Create Folder'),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: folders.length,
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
            itemBuilder: (context, index) {
              final folder = folders[index];
              return ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: folder.folderColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.folder_rounded,
                    color: folder.folderColor,
                  ),
                ),
                title: Text(
                  folder.name,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: const Text('0 documents'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  setState(() {
                    _selectedFolderId = folder.id;
                    _selectedTab = 0;
                  });
                },
                onLongPress: () => _showFolderMenu(folder),
              );
            },
          ),
        ),
      ],
    );
  }

  List _sortDocuments(List documents) {
    final sorted = List.of(documents);
    switch (_sortBy) {
      case 'name':
        sorted.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'size':
        sorted.sort((a, b) => a.fileSize.compareTo(b.fileSize));
        break;
      case 'date':
      default:
        sorted.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }
    if (_sortOrder == 'desc') {
      return sorted.reversed.toList();
    }
    return sorted;
  }

  void _onDocumentTap(doc) {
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
      context.push(
        '${RouteNames.viewer}?path=${Uri.encodeComponent(doc.filePath)}&title=${Uri.encodeComponent(doc.title)}',
      );
    }
  }

  void _onDocumentLongPress(doc) {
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

  void _toggleSelectAll(int totalCount) {
    final documents = ref.read(documentProvider);
    setState(() {
      if (_selectedIds.length == totalCount) {
        _selectedIds.clear();
      } else {
        _selectedIds = documents.map((d) => d.id).toSet();
      }
    });
  }

  void _deleteSelected() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Documents'),
        content: Text('Delete ${_selectedIds.length} document(s)?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              for (final id in _selectedIds) {
                ref.read(documentProvider.notifier).deleteDocument(id);
              }
              _clearSelection();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _shareSelected() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sharing ${_selectedIds.length} document(s)...')),
    );
  }

  void _showDocumentMenu(doc) {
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
                _showRenameDialog(doc.id, doc.title);
              },
            ),
            ListTile(
              leading: const Icon(Icons.folder_rounded),
              title: const Text('Move to Folder'),
              onTap: () {
                Navigator.pop(ctx);
                _showMoveToFolderDialog(doc.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_rounded),
              title: const Text('Share'),
              onTap: () {
                Navigator.pop(ctx);
                Share.shareXFiles([XFile(doc.filePath)], text: doc.title);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_rounded, color: Theme.of(context).colorScheme.error),
              title: Text('Delete', style: TextStyle(color: Theme.of(context).colorScheme.error)),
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

  void _showFolderMenu(folder) {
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
                _showFolderRenameDialog(folder);
              },
            ),
            ListTile(
              leading: const Icon(Icons.palette_rounded),
              title: const Text('Change Color'),
              onTap: () {
                Navigator.pop(ctx);
                _showFolderColorDialog(folder);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_rounded, color: Theme.of(context).colorScheme.error),
              title: Text('Delete', style: TextStyle(color: Theme.of(context).colorScheme.error)),
              onTap: () {
                Navigator.pop(ctx);
                ref.read(folderProvider.notifier).deleteFolder(folder.id);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showFolderRenameDialog(folder) {
    final controller = TextEditingController(text: folder.name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename Folder'),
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
                  .read(folderProvider.notifier)
                  .renameFolder(folder.id, controller.text);
            },
            child: const Text('Rename'),
          ),
        ],
      ),
    );
  }

  void _showFolderColorDialog(folder) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Folder Color'),
        content: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: folder_colors.folderColors.map((colorValue) {
            final color = Color(colorValue);
            final isSelected = folder.color == colorValue;
            return GestureDetector(
              onTap: () {
                Navigator.pop(ctx);
                ref
                    .read(folderProvider.notifier)
                    .changeFolderColor(folder.id, colorValue);
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: isSelected
                      ? Border.all(
                          color: Theme.of(context).colorScheme.onSurface,
                          width: 3,
                        )
                      : null,
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 20)
                    : null,
              ),
            );
          }).toList(),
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

  void _showRenameDialog(String id, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(documentProvider.notifier).renameDocument(id, controller.text);
            },
            child: const Text('Rename'),
          ),
        ],
      ),
    );
  }

  void _showMoveToFolderDialog(String docId) {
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
                      leading: Icon(Icons.folder_rounded, color: folder.folderColor),
                      title: Text(folder.name),
                      onTap: () {
                        Navigator.pop(ctx);
                        ref.read(documentProvider.notifier).moveToFolder(docId, folder.id);
                      },
                    );
                  },
                ),
              ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        ],
      ),
    );
  }

  void _showCreateFolderDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Folder'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Folder Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                Navigator.pop(ctx);
                final folder = Folder(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: controller.text.trim(),
                  createdAt: DateTime.now(),
                );
                ref.read(folderProvider.notifier).saveFolder(folder);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}

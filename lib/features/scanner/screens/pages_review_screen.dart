import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/router/route_names.dart';
import '../providers/scanner_provider.dart';

/// Multi-page review screen — shows all captured pages.
/// User can tap any page to crop it, reorder, or delete.
/// Like CamScanner's page review after batch capture.
class PagesReviewScreen extends ConsumerStatefulWidget {
  const PagesReviewScreen({super.key});

  @override
  ConsumerState<PagesReviewScreen> createState() => _PagesReviewScreenState();
}

class _PagesReviewScreenState extends ConsumerState<PagesReviewScreen> {
  bool _isReordering = false;

  @override
  Widget build(BuildContext context) {
    final scannerState = ref.watch(scannerProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('${scannerState.pageCount} Pages'),
        actions: [
          // Reorder toggle
          IconButton(
            icon: Icon(
              _isReordering ? Icons.done_rounded : Icons.swap_vert_rounded,
            ),
            onPressed: () => setState(() => _isReordering = !_isReordering),
            tooltip: _isReordering ? 'Done Reordering' : 'Reorder Pages',
          ),
          // Add more pages
          IconButton(
            icon: const Icon(Icons.add_a_photo_rounded),
            onPressed: () {
              Navigator.pop(context); // Go back to scanner to capture more
            },
            tooltip: 'Add More Pages',
          ),
        ],
      ),
      body: Column(
        children: [
          // Pages grid
          Expanded(
            child: _isReordering
                ? _buildReorderableList(scannerState)
                : _buildPagesGrid(scannerState),
          ),

          // Bottom actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  // Crop all button
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _cropAllPages(scannerState),
                      icon: const Icon(Icons.crop_rounded),
                      label: const Text('Crop All'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Process button
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: () => _processAllPages(scannerState),
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Process & Save'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Grid view of all pages.
  Widget _buildPagesGrid(scannerState) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.7,
      ),
      itemCount: scannerState.pageCount,
      itemBuilder: (context, index) {
        return _buildPageCard(scannerState, index);
      },
    );
  }

  /// Reorderable list view.
  Widget _buildReorderableList(scannerState) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: scannerState.pageCount,
      onReorder: (oldIndex, newIndex) {
        ref.read(scannerProvider.notifier).reorderImages(oldIndex, newIndex);
      },
      itemBuilder: (context, index) {
        return Padding(
          key: ValueKey('page_$index'),
          padding: const EdgeInsets.only(bottom: 8),
          child: _buildPageListTile(scannerState, index),
        );
      },
    );
  }

  /// Page card for grid view.
  Widget _buildPageCard(dynamic scannerState, int index) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => _cropSinglePage(index),
      child: Stack(
        children: [
          // Page image
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(scannerState.capturedImages[index]),
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (ctx, err, st) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.image, color: Colors.grey),
                ),
              ),
            ),
          ),

          // Page number badge
          Positioned(
            top: 4,
            left: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // Crop hint icon
          Positioned(
            bottom: 4,
            right: 4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.8),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(
                Icons.crop_rounded,
                color: Colors.white,
                size: 14,
              ),
            ),
          ),

          // Delete button
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _deletePage(index),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.8),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Page list tile for reorderable view.
  Widget _buildPageListTile(dynamic scannerState, int index) {
    return Dismissible(
      key: ValueKey('page_$index'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _deletePage(index),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.file(
            File(scannerState.capturedImages[index]),
            width: 50,
            height: 60,
            fit: BoxFit.cover,
            errorBuilder: (ctx, err, st) => Container(
              width: 50,
              height: 60,
              color: Colors.grey[200],
              child: const Icon(Icons.image, color: Colors.grey),
            ),
          ),
        ),
        title: Text('Page ${index + 1}'),
        subtitle: const Text('Tap to crop'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.crop_rounded, size: 20),
              onPressed: () => _cropSinglePage(index),
            ),
            if (_isReordering)
              const Icon(Icons.drag_handle_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  /// Crop a single page.
  void _cropSinglePage(int index) {
    final state = ref.read(scannerProvider);
    final imagePath = state.capturedImages[index];

    // Navigate to crop screen with page index so it updates the correct page
    context.push(
      '${RouteNames.crop}?path=${Uri.encodeComponent(imagePath)}&pageIndex=$index',
    );
  }

  /// Delete a page after confirmation.
  void _deletePage(int index) {
    final state = ref.read(scannerProvider);
    if (state.pageCount <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot delete the only page')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Page'),
        content: Text('Delete page ${index + 1}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(scannerProvider.notifier).removeImage(index);
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  /// Crop all pages one by one.
  void _cropAllPages(dynamic scannerState) {
    // Start with first uncropped page, then navigate through all
    _cropSinglePage(0);
  }

  /// Process all pages → filter screen → save as multi-page PDF.
  void _processAllPages(dynamic scannerState) {
    if (!scannerState.hasImages) return;

    // Pass all image paths to filter screen
    final allPaths = scannerState.capturedImages.map(Uri.encodeComponent).join(',');
    context.push('${RouteNames.filter}?paths=$allPaths');
  }
}

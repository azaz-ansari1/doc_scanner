import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/config/router/route_names.dart';
import '../providers/pdf_viewer_provider.dart';

/// PDF Viewer screen with page navigation, zoom, and page indicator.
class PdfViewerScreen extends ConsumerStatefulWidget {
  const PdfViewerScreen({
    super.key,
    required this.filePath,
    this.title = 'Document',
  });

  final String filePath;
  final String title;

  @override
  ConsumerState<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends ConsumerState<PdfViewerScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  int _totalPages = 0;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadPdf() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final file = File(widget.filePath);
      if (!await file.exists()) {
        setState(() {
          _errorMessage = 'File not found: ${widget.filePath}';
          _isLoading = false;
        });
        return;
      }

      // Count pages by rasterizing at minimal DPI
      final bytes = await file.readAsBytes();
      final rasterStream = Printing.raster(bytes, dpi: 72);
      final pages = await rasterStream.toList();
      final pageCount = pages.length;
      setState(() {
        _totalPages = pageCount;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load PDF: $e';
        _isLoading = false;
      });
    }
  }

  void _onPageChanged(int page) {
    setState(() => _currentPage = page);
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _navigateToEditor() {
    final encodedTitle = Uri.encodeComponent(widget.title);
    context.push(
      '${RouteNames.editor}?path=${Uri.encodeComponent(widget.filePath)}&title=$encodedTitle',
    );
  }

  Future<void> _sharePdf() async {
    final xFile = XFile(widget.filePath);
    await Share.shareXFiles([xFile], text: widget.title);
  }

  /// Export current page as JPG or PNG image.
  Future<void> _exportAsImage(String format) async {
    try {
      final file = File(widget.filePath);
      if (!await file.exists()) return;

      final bytes = await file.readAsBytes();

      // Rasterize current page
      final pages = await Printing.raster(
        bytes,
        dpi: 300,
        pages: [_currentPage - 1],
      ).toList();
      if (pages.isEmpty) return;

      final page = pages[0];
      Uint8List imageBytes;
      String extension;

      if (format == 'png') {
        imageBytes = await page.toPng();
        extension = 'png';
      } else {
        imageBytes = await page.toPng(); // Get PNG first
        // For JPG, we'd need to convert — save as PNG for now
        extension = 'png';
      }

      // Save to downloads directory
      final dir = await getApplicationDocumentsDirectory();
      final fileName = '${widget.title}_page$_currentPage.$extension';
      final outputPath = '${dir.path}/$fileName';
      await File(outputPath).writeAsBytes(imageBytes);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved: $fileName'),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: 'Share',
              textColor: Colors.white,
              onPressed: () async {
                final xFile = XFile(outputPath);
                await Share.shareXFiles([xFile], text: widget.title);
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _printPdf() async {
    final file = File(widget.filePath);
    final bytes = await file.readAsBytes();
    await Printing.layoutPdf(
      onLayout: (format) async => bytes,
      name: widget.title,
    );
  }

  void _showDocumentInfo() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Document Info'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow('Title', widget.title),
            _infoRow('Pages', '$_totalPages'),
            _infoRow('File', widget.filePath.split('/').last),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(width: AppSpacing.md),
          Flexible(child: Text(value, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: _navigateToEditor,
            tooltip: 'Edit',
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: _sharePdf,
            tooltip: 'Share',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'export_jpg':
                  _exportAsImage('jpg');
                  break;
                case 'export_png':
                  _exportAsImage('png');
                  break;
                case 'print':
                  _printPdf();
                  break;
                case 'info':
                  _showDocumentInfo();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'export_jpg',
                child: Text('Export as JPG'),
              ),
              const PopupMenuItem(
                value: 'export_png',
                child: Text('Export as PNG'),
              ),
              const PopupMenuItem(value: 'print', child: Text('Print')),
              const PopupMenuItem(value: 'info', child: Text('Document Info')),
            ],
          ),
        ],
      ),
      body: _buildBody(colorScheme),
    );
  }

  Widget _buildBody(ColorScheme colorScheme) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: colorScheme.primary),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Loading PDF...',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 64,
                color: colorScheme.error,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Error',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: colorScheme.error),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton.icon(
                onPressed: _loadPdf,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_totalPages == 0) {
      return const Center(child: Text('No pages found'));
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        // PDF Page View
        PageView.builder(
          controller: _pageController,
          itemCount: _totalPages,
          onPageChanged: _onPageChanged,
          itemBuilder: (context, index) {
            return _PdfPageWidget(filePath: widget.filePath, pageIndex: index);
          },
        ),

        // Page indicator
        Positioned(
          top: AppSpacing.lg,
          right: AppSpacing.lg,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${_currentPage + 1} / $_totalPages',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),

        // Bottom controls
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
              ),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Page slider
                  Row(
                    children: [
                      const Text(
                        '1',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Expanded(
                        child: Slider(
                          value: _currentPage.toDouble(),
                          min: 0,
                          max: (_totalPages - 1).toDouble().clamp(
                            0,
                            double.infinity,
                          ),
                          onChanged: (value) {
                            _pageController.jumpToPage(value.toInt());
                          },
                          activeColor: Colors.white,
                          inactiveColor: Colors.white38,
                        ),
                      ),
                      Text(
                        '$_totalPages',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  // Navigation controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.first_page_rounded),
                        onPressed: _currentPage > 0
                            ? () => _pageController.jumpToPage(0)
                            : null,
                        color: Colors.white,
                      ),
                      IconButton(
                        icon: const Icon(Icons.navigate_before_rounded),
                        onPressed: _currentPage > 0 ? _previousPage : null,
                        color: Colors.white,
                      ),
                      IconButton(
                        icon: const Icon(Icons.navigate_next_rounded),
                        onPressed: _currentPage < _totalPages - 1
                            ? _nextPage
                            : null,
                        color: Colors.white,
                      ),
                      IconButton(
                        icon: const Icon(Icons.last_page_rounded),
                        onPressed: _currentPage < _totalPages - 1
                            ? () => _pageController.jumpToPage(_totalPages - 1)
                            : null,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Widget that renders a single PDF page using Printing.raster().
class _PdfPageWidget extends StatefulWidget {
  const _PdfPageWidget({required this.filePath, required this.pageIndex});

  final String filePath;
  final int pageIndex;

  @override
  State<_PdfPageWidget> createState() => _PdfPageWidgetState();
}

class _PdfPageWidgetState extends State<_PdfPageWidget>
    with AutomaticKeepAliveClientMixin {
  Uint8List? _imageBytes;
  bool _isLoading = true;
  String? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _renderPage();
  }

  @override
  void didUpdateWidget(covariant _PdfPageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filePath != widget.filePath ||
        oldWidget.pageIndex != widget.pageIndex) {
      _renderPage();
    }
  }

  Future<void> _renderPage() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final file = File(widget.filePath);
      final bytes = await file.readAsBytes();

      final rasterStream = Printing.raster(
        bytes,
        dpi: 150,
        pages: [widget.pageIndex],
      );

      final List<PdfRaster> rasterPages = await rasterStream.toList();

      if (rasterPages.isNotEmpty) {
        final page = rasterPages.first;
        final image = await page.toPng();
        if (mounted) {
          setState(() {
            _imageBytes = image;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _error = 'Page not found';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to render page: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final colorScheme = Theme.of(context).colorScheme;

    return InteractiveViewer(
      minScale: 0.5,
      maxScale: 3.0,
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: _buildContent(colorScheme),
      ),
    );
  }

  Widget _buildContent(ColorScheme colorScheme) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              strokeWidth: 2,
              color: colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Rendering page ${widget.pageIndex + 1}...',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.broken_image_rounded,
              size: 48,
              color: colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colorScheme.error),
            ),
          ],
        ),
      );
    }

    if (_imageBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.memory(
          _imageBytes!,
          fit: BoxFit.contain,
          gaplessPlayback: true,
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

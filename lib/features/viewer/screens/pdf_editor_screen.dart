import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:printing/printing.dart';
import '../../../core/constants/app_spacing.dart';
import '../providers/pdf_editor_provider.dart';
import '../services/pdf_annotation_service.dart';

/// PDF Editor screen with annotation tools.
class PdfEditorScreen extends ConsumerStatefulWidget {
  const PdfEditorScreen({
    super.key,
    required this.filePath,
    this.title = 'Edit Document',
  });

  final String filePath;
  final String title;

  @override
  ConsumerState<PdfEditorScreen> createState() => _PdfEditorScreenState();
}

class _PdfEditorScreenState extends ConsumerState<PdfEditorScreen> {
  @override
  Widget build(BuildContext context) {
    final editorState = ref.watch(pdfEditorProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          // Undo
          IconButton(
            icon: const Icon(Icons.undo_rounded),
            onPressed: editorState.canUndo
                ? () => ref.read(pdfEditorProvider.notifier).undo()
                : null,
            tooltip: 'Undo',
          ),
          // Redo
          IconButton(
            icon: const Icon(Icons.redo_rounded),
            onPressed: editorState.canRedo
                ? () => ref.read(pdfEditorProvider.notifier).redo()
                : null,
            tooltip: 'Redo',
          ),
          // Save
          TextButton(
            onPressed: () async {
              // Show saving indicator
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Saving annotations to PDF...'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }

              // Convert annotations to maps
              final annotationMaps = editorState.annotations
                  .map((a) => {
                        'tool': a.tool.index,
                        'x': a.position.dx,
                        'y': a.position.dy,
                        'color': a.color,
                        'text': a.text,
                        'page': 0, // Default to first page
                      })
                  .toList();

              // Save to Hive for persistence
              final box = Hive.box('pdf_annotations');
              await box.put(widget.filePath, annotationMaps);

              // Render annotations onto actual PDF file
              final annotatedPath = await PdfAnnotationService.saveAnnotatedPdf(
                originalPdfPath: widget.filePath,
                annotations: annotationMaps,
              );

              // Copy annotated PDF back to original location
              if (annotatedPath != widget.filePath) {
                await File(annotatedPath).copy(widget.filePath);
              }

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Annotations saved to PDF'),
                    backgroundColor: Colors.green,
                  ),
                );
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Canvas / Document view - renders actual PDF with annotations
          Expanded(
            child: GestureDetector(
              onTapDown: (details) {
                if (editorState.activeTool != PdfTool.none) {
                  ref
                      .read(pdfEditorProvider.notifier)
                      .addAnnotation(details.localPosition);
                }
              },
              child: Container(
                margin: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: PdfPreview(
                  filePath: widget.filePath,
                  annotations: editorState.annotations,
                ),
              ),
            ),
          ),

          // Tool bar
          Container(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.sm,
              horizontal: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Tool buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _ToolButton(
                        icon: Icons.highlight_rounded,
                        label: 'Highlight',
                        isActive: editorState.activeTool == PdfTool.highlight,
                        color: Colors.yellow,
                        onTap: () => ref
                            .read(pdfEditorProvider.notifier)
                            .setTool(PdfTool.highlight),
                      ),
                      _ToolButton(
                        icon: Icons.format_underlined_rounded,
                        label: 'Underline',
                        isActive: editorState.activeTool == PdfTool.underline,
                        color: Colors.blue,
                        onTap: () => ref
                            .read(pdfEditorProvider.notifier)
                            .setTool(PdfTool.underline),
                      ),
                      _ToolButton(
                        icon: Icons.brush_rounded,
                        label: 'Freehand',
                        isActive: editorState.activeTool == PdfTool.freehand,
                        color: Colors.red,
                        onTap: () => ref
                            .read(pdfEditorProvider.notifier)
                            .setTool(PdfTool.freehand),
                      ),
                      _ToolButton(
                        icon: Icons.text_fields_rounded,
                        label: 'Text',
                        isActive: editorState.activeTool == PdfTool.text,
                        color: Colors.black,
                        onTap: () => ref
                            .read(pdfEditorProvider.notifier)
                            .setTool(PdfTool.text),
                      ),
                      _ToolButton(
                        icon: Icons.note_add_rounded,
                        label: 'Note',
                        isActive: editorState.activeTool == PdfTool.note,
                        color: Colors.amber,
                        onTap: () => ref
                            .read(pdfEditorProvider.notifier)
                            .setTool(PdfTool.note),
                      ),
                      _ToolButton(
                        icon: Icons.draw_rounded,
                        label: 'Sign',
                        isActive: editorState.activeTool == PdfTool.signature,
                        color: Colors.indigo,
                        onTap: () => ref
                            .read(pdfEditorProvider.notifier)
                            .setTool(PdfTool.signature),
                      ),
                      _ToolButton(
                        icon: Icons.cleaning_services_rounded,
                        label: 'Eraser',
                        isActive: editorState.activeTool == PdfTool.eraser,
                        color: Colors.grey,
                        onTap: () => ref
                            .read(pdfEditorProvider.notifier)
                            .setTool(PdfTool.eraser),
                      ),
                    ],
                  ),

                  // Color picker row (when tool is active)
                  if (editorState.activeTool != PdfTool.none &&
                      editorState.activeTool != PdfTool.eraser) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        const Text('Color: '),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: PdfEditorColors.colors.map((color) {
                                final isSelected =
                                    color.value == editorState.selectedColor;
                                return GestureDetector(
                                  onTap: () => ref
                                      .read(pdfEditorProvider.notifier)
                                      .setColor(color.value),
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    margin: const EdgeInsets.only(right: 6),
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                      border: isSelected
                                          ? Border.all(
                                              color: Colors.white,
                                              width: 2,
                                            )
                                          : null,
                                      boxShadow: isSelected
                                          ? [
                                              BoxShadow(
                                                color: color.withOpacity(0.5),
                                                blurRadius: 4,
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: isSelected
                                        ? const Icon(
                                            Icons.check,
                                            color: Colors.white,
                                            size: 14,
                                          )
                                        : null,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tool button in the editor toolbar.
class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isActive
                  ? colorScheme.primary.withOpacity(0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: isActive
                  ? colorScheme.primary
                  : color ?? colorScheme.onSurfaceVariant,
              size: 22,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isActive
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
              fontWeight: isActive ? FontWeight.w600 : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget that renders a PDF page with annotations overlaid.
class PdfPreview extends StatefulWidget {
  const PdfPreview({
    super.key,
    required this.filePath,
    required this.annotations,
  });

  final String filePath;
  final List<PdfAnnotation> annotations;

  @override
  State<PdfPreview> createState() => _PdfPreviewState();
}

class _PdfPreviewState extends State<PdfPreview> {
  ui.Image? _pageImage;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPdfPage();
  }

  @override
  void didUpdateWidget(PdfPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filePath != widget.filePath) {
      _loadPdfPage();
    }
  }

  Future<void> _loadPdfPage() async {
    setState(() => _isLoading = true);

    try {
      final file = File(widget.filePath);
      if (!await file.exists()) {
        setState(() => _isLoading = false);
        return;
      }

      final bytes = await file.readAsBytes();
      final pages = await Printing.raster(bytes, dpi: 150, pages: [0]).toList();

      if (pages.isNotEmpty) {
        final pngBytes = await pages[0].toPng();
        final codec = await ui.instantiateImageCodec(pngBytes);
        final frame = await codec.getNextFrame();
        if (mounted) {
          setState(() {
            _pageImage = frame.image;
            _isLoading = false;
          });
        }
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _pageImage?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_pageImage == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text('Failed to load PDF', style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            // PDF page image
            Center(
              child: AspectRatio(
                aspectRatio: _pageImage!.width / _pageImage!.height,
                child: RawImage(
                  image: _pageImage,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            // Annotations overlay
            ...widget.annotations.map((annotation) {
              return Positioned(
                left: annotation.position.dx,
                top: annotation.position.dy,
                child: _buildAnnotationMarker(annotation),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildAnnotationMarker(PdfAnnotation annotation) {
    final color = Color(annotation.color);

    switch (annotation.tool) {
      case PdfTool.highlight:
        return Container(
          width: 40,
          height: 12,
          color: color.withOpacity(0.4),
        );
      case PdfTool.underline:
        return Container(
          width: 40,
          height: 2,
          color: color,
        );
      case PdfTool.freehand:
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        );
      case PdfTool.text:
        return Container(
          padding: const EdgeInsets.all(2),
          color: Colors.white.withOpacity(0.8),
          child: Text(
            annotation.text ?? 'Text',
            style: TextStyle(color: color, fontSize: 12),
          ),
        );
      case PdfTool.note:
        return Container(
          padding: const EdgeInsets.all(4),
          constraints: const BoxConstraints(maxWidth: 100),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.3),
            border: Border.all(color: Colors.amber),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            annotation.text ?? 'Note',
            style: const TextStyle(fontSize: 10),
          ),
        );
      case PdfTool.signature:
        return Container(
          width: 60,
          height: 20,
          decoration: BoxDecoration(border: Border.all(color: color)),
          child: Center(
            child: Text(
              annotation.text ?? 'Sign',
              style: TextStyle(color: color, fontSize: 8),
            ),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

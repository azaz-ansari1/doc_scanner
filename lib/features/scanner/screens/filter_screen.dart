import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../core/config/router/route_names.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/models/document.dart';
import '../../documents/providers/document_provider.dart';
import '../providers/scanner_provider.dart';
import '../services/image_service.dart';
import '../services/pdf_service.dart';

/// Filter screen for applying image adjustments to scanned documents.
class FilterScreen extends ConsumerStatefulWidget {
  const FilterScreen({
    super.key,
    required this.imagePath,
    this.allImagePaths,
  });

  final String imagePath;
  final List<String>? allImagePaths; // All pages for multi-page mode

  @override
  ConsumerState<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends ConsumerState<FilterScreen> {
  ImageFilterType _selectedFilter = ImageFilterType.original;
  double _brightness = 0;
  double _contrast = 1;
  String? _filteredImagePath;
  bool _isProcessing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _filteredImagePath = widget.imagePath;
  }

  Future<void> _applyFilter(ImageFilterType filter) async {
    setState(() {
      _selectedFilter = filter;
      _isProcessing = true;
    });

    final result = await ImageService.applyFilter(
      widget.imagePath,
      filter: filter,
      brightness: _brightness,
      contrast: _contrast,
    );

    setState(() {
      _filteredImagePath = result;
      _isProcessing = false;
    });
  }

  Future<void> _updateBrightness(double value) async {
    setState(() => _brightness = value);
    await _applyFilter(_selectedFilter);
  }

  Future<void> _updateContrast(double value) async {
    setState(() => _contrast = value);
    await _applyFilter(_selectedFilter);
  }

  /// Generate PDF from the filtered image and save document to Hive.
  Future<void> _onConfirm() async {
    setState(() => _isSaving = true);

    try {
      final imagePath = _filteredImagePath ?? widget.imagePath;
      final scannerState = ref.read(scannerProvider);

      // Collect all captured images (current filtered one + any others in multi-page mode)
      final List<String> imagePaths = [];

      // Priority: 1. widget.allImagePaths (from multi-page navigation)
      //           2. scannerState.capturedImages (from scanner session)
      //           3. Single image
      if (widget.allImagePaths != null && widget.allImagePaths!.isNotEmpty) {
        // Multi-page mode: use all passed paths
        imagePaths.addAll(widget.allImagePaths!);
        // Replace the first image with the filtered version if it's the one being edited
        if (imagePaths.isNotEmpty) {
          imagePaths[0] = imagePath;
        }
      } else if (scannerState.hasImages) {
        // Use all captured images from the scanner session
        for (final path in scannerState.capturedImages) {
          imagePaths.add(path);
        }
        // Replace the last image with the filtered version if it's the one being edited
        if (imagePaths.isNotEmpty) {
          imagePaths[imagePaths.length - 1] = imagePath;
        }
      } else {
        // Single image (e.g., from gallery import)
        imagePaths.add(imagePath);
      }

      // Generate PDF
      final title = 'Scan_${DateTime.now().millisecondsSinceEpoch}';
      final pdfPath = await PdfService.generatePdf(
        imagePaths: imagePaths,
        title: title,
      );

      // Generate thumbnail
      final thumbnailPath = await ImageService.generateThumbnail(imagePath);

      // Get file size
      final fileSize = await PdfService.getFileSize(pdfPath);

      // Create Document object
      final document = Document(
        id: const Uuid().v4(),
        title: title,
        filePath: pdfPath,
        thumbnailPath: thumbnailPath,
        pageCount: imagePaths.length,
        fileSize: fileSize,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save to Hive via document provider
      await ref.read(documentProvider.notifier).saveDocument(document);

      // Clear scanner state
      ref.read(scannerProvider.notifier).clearAll();

      if (!mounted) return;

      // Show success and navigate to home
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Document saved: ${document.title}'),
          backgroundColor: Colors.green,
        ),
      );

      // Navigate to home
      context.go(RouteNames.home);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save document: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Adjust Filter'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _onConfirm,
            child: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Image preview
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.md),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.file(
                      File(_filteredImagePath ?? widget.imagePath),
                      fit: BoxFit.contain,
                      width: double.infinity,
                      errorBuilder: (ctx, err, st) => Container(
                        color: Colors.grey[300],
                        child: const Center(
                          child: Icon(Icons.image, size: 48),
                        ),
                      ),
                    ),
                    if (_isProcessing)
                      Container(
                        color: Colors.black38,
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Filter options
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
              ),
              itemCount: _filters.length,
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == filter.type;
                return GestureDetector(
                  onTap: () => _applyFilter(filter.type),
                  child: Container(
                    width: 80,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(AppSpacing.sm),
                            border: Border.all(
                              color: isSelected
                                  ? colorScheme.primary
                                  : Colors.grey[300]!,
                              width: isSelected ? 3 : 1,
                            ),
                            image: DecorationImage(
                              image: FileImage(File(widget.imagePath)),
                              fit: BoxFit.cover,
                              colorFilter: filter.colorFilter,
                            ),
                          ),
                          child: isSelected
                              ? Icon(
                                  Icons.check_circle_rounded,
                                  color: colorScheme.primary,
                                )
                              : null,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          filter.label,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: isSelected
                                    ? colorScheme.primary
                                    : null,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : null,
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Brightness and Contrast sliders
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.brightness_6_rounded, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    const Text('Brightness'),
                    Expanded(
                      child: Slider(
                        value: _brightness,
                        min: -1,
                        max: 1,
                        onChanged: _updateBrightness,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.contrast_rounded, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    const Text('Contrast'),
                    Expanded(
                      child: Slider(
                        value: _contrast,
                        min: 0.5,
                        max: 2,
                        onChanged: _updateContrast,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isSaving ? null : _onConfirm,
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Save Document'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Filter definition for display.
class _FilterDef {
  const _FilterDef({
    required this.type,
    required this.label,
    this.colorFilter,
  });

  final ImageFilterType type;
  final String label;
  final ColorFilter? colorFilter;
}

const _filters = [
  _FilterDef(
    type: ImageFilterType.original,
    label: 'Original',
  ),
  _FilterDef(
    type: ImageFilterType.autoEnhance,
    label: 'Auto Enhance',
    colorFilter: ColorFilter.linearToSrgbGamma(),
  ),
  _FilterDef(
    type: ImageFilterType.color,
    label: 'Color',
    colorFilter: ColorFilter.srgbToLinearGamma(),
  ),
  _FilterDef(
    type: ImageFilterType.magicColor,
    label: 'Magic Color',
    colorFilter: ColorFilter.linearToSrgbGamma(),
  ),
  _FilterDef(
    type: ImageFilterType.blackAndWhite,
    label: 'B&W',
    colorFilter: ColorFilter.matrix([
      0.2126, 0.7152, 0.0722, 0, 0,
      0.2126, 0.7152, 0.0722, 0, 0,
      0.2126, 0.7152, 0.0722, 0, 0,
      0, 0, 0, 1, 0,
    ]),
  ),
  _FilterDef(
    type: ImageFilterType.sharpDocument,
    label: 'Sharp Doc',
    colorFilter: ColorFilter.matrix([
      0.33, 0.33, 0.33, 0, 0,
      0.33, 0.33, 0.33, 0, 0,
      0.33, 0.33, 0.33, 0, 0,
      0, 0, 0, 1, 0,
    ]),
  ),
  _FilterDef(
    type: ImageFilterType.grayscale,
    label: 'Grayscale',
    colorFilter: ColorFilter.matrix([
      0.33, 0.33, 0.33, 0, 0,
      0.33, 0.33, 0.33, 0, 0,
      0.33, 0.33, 0.33, 0, 0,
      0, 0, 0, 1, 0,
    ]),
  ),
];

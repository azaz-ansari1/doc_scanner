import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../services/pdf_tools_service.dart';

/// Screen for compressing a PDF file.
class CompressPdfScreen extends ConsumerStatefulWidget {
  const CompressPdfScreen({
    super.key,
    required this.filePath,
    this.fileName = 'Document',
  });

  final String filePath;
  final String fileName;

  @override
  ConsumerState<CompressPdfScreen> createState() => _CompressPdfScreenState();
}

class _CompressPdfScreenState extends ConsumerState<CompressPdfScreen> {
  String _compressionLevel = 'medium';
  bool _isProcessing = false;
  String _originalSize = '';
  String _compressedSize = '';

  final _compressionOptions = [
    _CompressionOption(
      level: 'low',
      title: 'Low',
      subtitle: 'Minimal compression, best quality',
      icon: Icons.high_quality_rounded,
      reduction: '~10%',
    ),
    _CompressionOption(
      level: 'medium',
      title: 'Medium',
      subtitle: 'Balanced compression and quality',
      icon: Icons.brightness_medium_rounded,
      reduction: '~30%',
    ),
    _CompressionOption(
      level: 'high',
      title: 'High',
      subtitle: 'Significant compression, good quality',
      icon: Icons.speed_rounded,
      reduction: '~50%',
    ),
    _CompressionOption(
      level: 'max',
      title: 'Maximum',
      subtitle: 'Smallest file size, reduced quality',
      icon: Icons.compress_rounded,
      reduction: '~70%',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadFileSize();
  }

  Future<void> _loadFileSize() async {
    final size = await PdfToolsService.getFileSizeFormatted(widget.filePath);
    setState(() => _originalSize = size);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Compress PDF')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // File info card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: colorScheme.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.picture_as_pdf_rounded,
                        color: colorScheme.error,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.fileName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Size: $_originalSize',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // Compression level
            Text(
              'Compression Level',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Choose how much to compress the file.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // Options
            ..._compressionOptions.map((option) {
              final isSelected = _compressionLevel == option.level;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Card(
                  color: isSelected
                      ? colorScheme.primaryContainer.withOpacity(0.3)
                      : null,
                  child: RadioListTile<String>(
                    value: option.level,
                    groupValue: _compressionLevel,
                    onChanged: (value) {
                      setState(() => _compressionLevel = value!);
                    },
                    title: Row(
                      children: [
                        Icon(option.icon, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                        Text(option.title),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            option.reduction,
                            style: TextStyle(
                              fontSize: 11,
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    subtitle: Text(option.subtitle),
                  ),
                ),
              );
            }),

            // Estimated size
            if (_originalSize.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Estimated size: ~${_getEstimatedSize()}',
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.xxl),

            // Compress button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isProcessing ? null : _compressFile,
                icon: _isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.compress_rounded),
                label: Text(_isProcessing ? 'Compressing...' : 'Compress PDF'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getEstimatedSize() {
    if (_originalSize.isEmpty) return '';
    final value = double.tryParse(_originalSize.split(' ').first) ?? 0;
    final unit = _originalSize.split(' ').last;

    final factor = switch (_compressionLevel) {
      'low' => 0.9,
      'medium' => 0.7,
      'high' => 0.5,
      'max' => 0.3,
      _ => 0.7,
    };

    final estimated = (value * factor).toStringAsFixed(1);
    return '$estimated $unit';
  }

  Future<void> _compressFile() async {
    setState(() => _isProcessing = true);

    try {
      final outputName = PdfToolsService.generateFileName('compressed');

      final result = await PdfToolsService.compressPdf(
        filePath: widget.filePath,
        compressionLevel: _compressionLevel,
        outputName: outputName,
      );

      final compressedSize = await PdfToolsService.getFileSizeFormatted(result);
      setState(() => _compressedSize = compressedSize);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Compressed to $_compressedSize')),
        );
        context.pop(result);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      setState(() => _isProcessing = false);
    }
  }
}

class _CompressionOption {
  const _CompressionOption({
    required this.level,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.reduction,
  });

  final String level;
  final String title;
  final String subtitle;
  final IconData icon;
  final String reduction;
}

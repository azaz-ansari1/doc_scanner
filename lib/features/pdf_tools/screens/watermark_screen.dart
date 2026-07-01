import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../services/pdf_tools_service.dart';

/// Screen for adding watermark to a PDF.
class WatermarkScreen extends ConsumerStatefulWidget {
  const WatermarkScreen({
    super.key,
    required this.filePath,
    this.fileName = 'Document',
  });

  final String filePath;
  final String fileName;

  @override
  ConsumerState<WatermarkScreen> createState() => _WatermarkScreenState();
}

class _WatermarkScreenState extends ConsumerState<WatermarkScreen> {
  String _watermarkType = 'text'; // 'text' or 'image'
  String _watermarkText = 'CONFIDENTIAL';
  double _opacity = 0.3;
  double _fontSize = 40;
  String _position = 'center'; // 'center', 'top', 'bottom', 'diagonal'
  bool _isProcessing = false;

  final _presetTexts = [
    'CONFIDENTIAL',
    'DRAFT',
    'DO NOT COPY',
    'SAMPLE',
    'COPYRIGHT',
    'INTERNAL USE ONLY',
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Watermark'),
        actions: [
          TextButton(
            onPressed: _isProcessing ? null : _applyWatermark,
            child: _isProcessing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Apply'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Watermark type
            Text(
              'Type',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'text',
                  label: Text('Text'),
                  icon: Icon(Icons.text_fields_rounded),
                ),
                ButtonSegment(
                  value: 'image',
                  label: Text('Image'),
                  icon: Icon(Icons.image_rounded),
                ),
              ],
              selected: {_watermarkType},
              onSelectionChanged: (types) {
                setState(() => _watermarkType = types.first);
              },
            ),

            const SizedBox(height: AppSpacing.xl),

            // Watermark text input
            if (_watermarkType == 'text') ...[
              Text(
                'Watermark Text',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: TextEditingController(text: _watermarkText),
                onChanged: (value) => _watermarkText = value,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter watermark text',
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // Preset texts
              Text(
                'Presets',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: _presetTexts.map((preset) {
                  return ActionChip(
                    label: Text(preset, style: const TextStyle(fontSize: 12)),
                    onPressed: () => setState(() => _watermarkText = preset),
                  );
                }).toList(),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Font size
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Font Size',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${_fontSize.toInt()}',
                    style: TextStyle(color: colorScheme.primary),
                  ),
                ],
              ),
              Slider(
                value: _fontSize,
                min: 20,
                max: 80,
                divisions: 12,
                onChanged: (value) => setState(() => _fontSize = value),
              ),
            ],

            if (_watermarkType == 'image') ...[
              // Image watermark placeholder
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: Column(
                    children: [
                      Icon(
                        Icons.add_photo_alternate_rounded,
                        size: 48,
                        color: colorScheme.onSurfaceVariant.withOpacity(0.5),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Tap to select watermark image',
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.xl),

            // Opacity
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Opacity',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${(_opacity * 100).toInt()}%',
                  style: TextStyle(color: colorScheme.primary),
                ),
              ],
            ),
            Slider(
              value: _opacity,
              min: 0.1,
              max: 1.0,
              divisions: 9,
              onChanged: (value) => setState(() => _opacity = value),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Position
            Text(
              'Position',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                _PositionChip(
                  label: 'Center',
                  icon: Icons.center_focus_strong_rounded,
                  isSelected: _position == 'center',
                  onTap: () => setState(() => _position = 'center'),
                ),
                _PositionChip(
                  label: 'Diagonal',
                  icon: Icons.swap_horiz_rounded,
                  isSelected: _position == 'diagonal',
                  onTap: () => setState(() => _position = 'diagonal'),
                ),
                _PositionChip(
                  label: 'Top',
                  icon: Icons.vertical_align_top_rounded,
                  isSelected: _position == 'top',
                  onTap: () => setState(() => _position = 'top'),
                ),
                _PositionChip(
                  label: 'Bottom',
                  icon: Icons.vertical_align_bottom_rounded,
                  isSelected: _position == 'bottom',
                  onTap: () => setState(() => _position = 'bottom'),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xl),

            // Preview
            Text(
              'Preview',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Document placeholder
                  Text(
                    'Document\nContent',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[400], fontSize: 16),
                  ),

                  // Watermark preview
                  if (_watermarkType == 'text')
                    Transform.rotate(
                      angle: _position == 'diagonal' ? 0.785 : 0,
                      child: Opacity(
                        opacity: _opacity,
                        child: Text(
                          _watermarkText,
                          style: TextStyle(
                            fontSize: _fontSize * 0.4,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            // Apply button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isProcessing ? null : _applyWatermark,
                icon: _isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.branding_watermark_rounded),
                label: Text(_isProcessing ? 'Applying...' : 'Apply Watermark'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _applyWatermark() async {
    if (_watermarkType == 'text' && _watermarkText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter watermark text')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final outputName = PdfToolsService.generateFileName('watermarked');

      await PdfToolsService.addTextWatermark(
        filePath: widget.filePath,
        watermarkText: _watermarkText,
        opacity: _opacity,
        fontSize: _fontSize,
        outputName: outputName,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Watermark added successfully')),
        );
        context.pop();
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

class _PositionChip extends StatelessWidget {
  const _PositionChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FilterChip(
      label: Text(label),
      avatar: Icon(icon, size: 16),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: colorScheme.primaryContainer,
    );
  }
}

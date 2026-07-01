import 'dart:io';
import 'dart:math';
import 'package:doc_scanner/features/scanner/providers/scanner_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import '../../../core/config/router/route_names.dart';
import '../../../core/constants/app_spacing.dart';
import '../services/ml_document_detector.dart';

/// Crop screen with smart auto-detection of document edges.
/// Automatically detects document boundaries like CamScanner.
class CropScreen extends ConsumerStatefulWidget {
  const CropScreen({super.key, required this.imagePath, this.pageIndex});

  final String imagePath;
  final int? pageIndex; // Index of page being cropped in multi-page mode

  @override
  ConsumerState<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends ConsumerState<CropScreen> {
  double _rotation = 0;
  bool _autoDetectEnabled = true;
  bool _isProcessing = false;
  bool _isDetecting = true;

  // Crop corner points (normalized 0-1)
  Offset _topLeft = const Offset(0.05, 0.05);
  Offset _topRight = const Offset(0.95, 0.05);
  Offset _bottomLeft = const Offset(0.05, 0.95);
  Offset _bottomRight = const Offset(0.95, 0.95);

  @override
  void initState() {
    super.initState();
    _detectEdges();
  }

  /// Auto-detect document edges using ML + classical CV.
  Future<void> _detectEdges() async {
    setState(() => _isDetecting = true);

    try {
      final file = File(widget.imagePath);
      if (!await file.exists()) {
        setState(() => _isDetecting = false);
        return;
      }

      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) {
        setState(() => _isDetecting = false);
        return;
      }

      // Try ML detector first, fall back to classical CV
      final corners = await MlDocumentDetector.detectDocument(widget.imagePath);

      if (corners != null && mounted) {
        setState(() {
          _topLeft = Offset(corners[0][0], corners[0][1]);
          _topRight = Offset(corners[1][0], corners[1][1]);
          _bottomRight = Offset(corners[2][0], corners[2][1]);
          _bottomLeft = Offset(corners[3][0], corners[3][1]);
          _isDetecting = false;
        });
      } else if (mounted) {
        // Fallback: use inset rectangle
        setState(() {
          _topLeft = const Offset(0.05, 0.05);
          _topRight = const Offset(0.95, 0.05);
          _bottomRight = const Offset(0.95, 0.95);
          _bottomLeft = const Offset(0.05, 0.95);
          _isDetecting = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isDetecting = false);
    }
  }

  void _rotateLeft() {
    setState(() => _rotation -= 90);
  }

  void _rotateRight() {
    setState(() => _rotation += 90);
  }

  void _resetCrop() {
    setState(() {
      _topLeft = const Offset(0.05, 0.05);
      _topRight = const Offset(0.95, 0.05);
      _bottomLeft = const Offset(0.05, 0.95);
      _bottomRight = const Offset(0.95, 0.95);
      _rotation = 0;
    });
  }

  /// Apply crop + perspective transform, then navigate.
  Future<void> _onConfirm() async {
    setState(() => _isProcessing = true);

    try {
      final file = File(widget.imagePath);
      if (!await file.exists()) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Image file not found')));
        }
        return;
      }

      final bytes = await file.readAsBytes();
      var image = img.decodeImage(bytes);
      if (image == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to decode image')),
          );
        }
        return;
      }

      // Apply rotation
      if (_rotation != 0) {
        image = img.copyRotate(image, angle: _rotation.toInt());
      }

      // Apply perspective transform using corner positions
      final corners = [
        Offset(_topLeft.dx * image.width, _topLeft.dy * image.height),
        Offset(_topRight.dx * image.width, _topRight.dy * image.height),
        Offset(_bottomRight.dx * image.width, _bottomRight.dy * image.height),
        Offset(_bottomLeft.dx * image.width, _bottomLeft.dy * image.height),
      ];

      image = _perspectiveTransform(image, corners);

      // Save cropped image
      final tempDir = Directory.systemTemp;
      final fileName = 'CROP_${const Uuid().v4()}.jpg';
      final outputPath = p.join(tempDir.path, fileName);
      await File(outputPath).writeAsBytes(img.encodeJpg(image, quality: 95));

      if (!mounted) return;

      if (widget.pageIndex != null) {
        // Multi-page mode: update the scanner state with cropped image
        final scannerState = ref.read(scannerProvider);
        final images = List<String>.from(scannerState.capturedImages);
        if (widget.pageIndex! < images.length) {
          images[widget.pageIndex!] = outputPath;
          ref.read(scannerProvider.notifier).updateImages(images);
        }
        // Navigate back to pages review screen
        context.pop();
      } else {
        // Single page mode: go to filter screen
        context.push(
          '${RouteNames.filter}?path=${Uri.encodeComponent(outputPath)}',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Crop failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  /// Perspective transform to straighten document.
  img.Image _perspectiveTransform(img.Image image, List<Offset> corners) {
    final wTop = _dist(corners[0], corners[1]);
    final wBot = _dist(corners[3], corners[2]);
    final outW = max(wTop, wBot).toInt();

    final hLeft = _dist(corners[0], corners[3]);
    final hRight = _dist(corners[1], corners[2]);
    final outH = max(hLeft, hRight).toInt();

    if (outW <= 0 || outH <= 0 || outW > 4096 || outH > 4096) {
      return image;
    }

    final result = img.Image(width: outW, height: outH);

    for (int y = 0; y < outH; y++) {
      for (int x = 0; x < outW; x++) {
        final u = x / outW;
        final v = y / outH;

        final srcX = _bilerp(
          u,
          v,
          corners[0].dx,
          corners[1].dx,
          corners[3].dx,
          corners[2].dx,
        );
        final srcY = _bilerp(
          u,
          v,
          corners[0].dy,
          corners[1].dy,
          corners[3].dy,
          corners[2].dy,
        );

        final sx = srcX.toInt().clamp(0, image.width - 1);
        final sy = srcY.toInt().clamp(0, image.height - 1);

        result.setPixel(x, y, image.getPixel(sx, sy));
      }
    }

    return result;
  }

  double _bilerp(
    double u,
    double v,
    double tl,
    double tr,
    double bl,
    double br,
  ) {
    return tl + (tr - tl) * u + (bl - tl) * v + (tl - tr + br - bl) * u * v;
  }

  double _dist(Offset a, Offset b) =>
      sqrt(pow(a.dx - b.dx, 2) + pow(a.dy - b.dy, 2));

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Crop Document'),
        actions: [
          TextButton(
            onPressed: _isProcessing ? null : _onConfirm,
            child: _isProcessing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Next', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Image preview with crop overlay
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Image
                Center(
                  child: Transform.rotate(
                    angle: _rotation * pi / 180,
                    child: Image.file(
                      File(widget.imagePath),
                      fit: BoxFit.contain,
                      errorBuilder: (ctx, err, st) => Container(
                        color: Colors.grey[900],
                        child: const Center(
                          child: Icon(
                            Icons.image,
                            size: 48,
                            color: Colors.white38,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Crop overlay
                CustomPaint(
                  painter: _CropOverlayPainter(
                    topLeft: _topLeft,
                    topRight: _topRight,
                    bottomLeft: _bottomLeft,
                    bottomRight: _bottomRight,
                  ),
                  size: Size.infinite,
                ),

                // Detecting indicator
                if (_isDetecting)
                  Container(
                    color: Colors.black38,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: colorScheme.primary),
                          const SizedBox(height: 12),
                          const Text(
                            'Detecting document edges...',
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Corner handles (draggable)
                if (!_isDetecting) ...[
                  _buildCornerHandle(
                    _topLeft,
                    (offset) => setState(() => _topLeft = offset),
                  ),
                  _buildCornerHandle(
                    _topRight,
                    (offset) => setState(() => _topRight = offset),
                  ),
                  _buildCornerHandle(
                    _bottomLeft,
                    (offset) => setState(() => _bottomLeft = offset),
                  ),
                  _buildCornerHandle(
                    _bottomRight,
                    (offset) => setState(() => _bottomRight = offset),
                  ),

                  // Edge midpoint handles for fine-tuning
                  _buildEdgeHandle(_topLeft, _topRight, (a, b) {
                    setState(() {
                      _topLeft = Offset(a.dx, a.dy);
                      _topRight = Offset(b.dx, b.dy);
                    });
                  }),
                ],
              ],
            ),
          ),

          // Controls
          Container(
            color: Colors.black,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                // Auto detect toggle
                Row(
                  children: [
                    Icon(
                      Icons.auto_fix_high_rounded,
                      color: _autoDetectEnabled
                          ? colorScheme.primary
                          : Colors.white54,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Auto Detect Edges',
                        style: TextStyle(
                          color: _autoDetectEnabled
                              ? Colors.white
                              : Colors.white54,
                          fontWeight: _autoDetectEnabled
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                    Switch(
                      value: _autoDetectEnabled,
                      onChanged: (value) {
                        setState(() => _autoDetectEnabled = value);
                        if (value) _detectEdges();
                      },
                      activeThumbColor: colorScheme.primary,
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.sm),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: _ControlButton(
                        icon: Icons.rotate_left_rounded,
                        label: 'Rotate',
                        onTap: _rotateLeft,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _ControlButton(
                        icon: Icons.rotate_right_rounded,
                        label: 'Rotate',
                        onTap: _rotateRight,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _ControlButton(
                        icon: Icons.restart_alt_rounded,
                        label: 'Reset',
                        onTap: _resetCrop,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _ControlButton(
                        icon: Icons.auto_awesome_rounded,
                        label: 'Detect',
                        onTap: _detectEdges,
                        highlight: true,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.md),

                // Confirm button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: _isProcessing ? null : _onConfirm,
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Apply Crop & Continue',
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCornerHandle(Offset position, Function(Offset) onDrag) {
    return Positioned(
      left: position.dx * MediaQuery.of(context).size.width - 16,
      top: position.dy * (MediaQuery.of(context).size.height * 0.7) - 16,
      child: GestureDetector(
        onPanUpdate: (details) {
          final w = MediaQuery.of(context).size.width;
          final h = MediaQuery.of(context).size.height * 0.7;
          final newX = (position.dx + details.delta.dx / w).clamp(0.0, 1.0);
          final newY = (position.dy + details.delta.dy / h).clamp(0.0, 1.0);
          onDrag(Offset(newX, newY));
        },
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 4,
              ),
            ],
          ),
          child: Icon(
            Icons.open_with_rounded,
            size: 18,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildEdgeHandle(Offset a, Offset b, Function(Offset, Offset) onDrag) {
    return Positioned(
      left: ((a.dx + b.dx) / 2) * MediaQuery.of(context).size.width - 12,
      top:
          ((a.dy + b.dy) / 2) * (MediaQuery.of(context).size.height * 0.7) - 12,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.6),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Crop overlay painter with darkened outside area and green border.
class _CropOverlayPainter extends CustomPainter {
  const _CropOverlayPainter({
    required this.topLeft,
    required this.topRight,
    required this.bottomLeft,
    required this.bottomRight,
  });

  final Offset topLeft;
  final Offset topRight;
  final Offset bottomLeft;
  final Offset bottomRight;

  @override
  void paint(Canvas canvas, Size size) {
    // Dark overlay outside crop area
    final overlayPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addPolygon([
        Offset(topLeft.dx * size.width, topLeft.dy * size.height),
        Offset(topRight.dx * size.width, topRight.dy * size.height),
        Offset(bottomRight.dx * size.width, bottomRight.dy * size.height),
        Offset(bottomLeft.dx * size.width, bottomLeft.dy * size.height),
      ], true)
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(path, overlayPaint);

    // Green crop border
    final borderPaint = Paint()
      ..color = const Color(0xFF00E676)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final cropPath = Path()
      ..moveTo(topLeft.dx * size.width, topLeft.dy * size.height)
      ..lineTo(topRight.dx * size.width, topRight.dy * size.height)
      ..lineTo(bottomRight.dx * size.width, bottomRight.dy * size.height)
      ..lineTo(bottomLeft.dx * size.width, bottomLeft.dy * size.height)
      ..close();

    canvas.drawPath(cropPath, borderPaint);

    // Grid lines (rule of thirds)
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    for (int i = 1; i <= 2; i++) {
      final t = i / 3.0;

      // Vertical
      final vx1 = topLeft.dx + (topRight.dx - topLeft.dx) * t;
      final vy1 = topLeft.dy + (topRight.dy - topLeft.dy) * t;
      final vx2 = bottomLeft.dx + (bottomRight.dx - bottomLeft.dx) * t;
      final vy2 = bottomLeft.dy + (bottomRight.dy - bottomLeft.dy) * t;
      canvas.drawLine(
        Offset(vx1 * size.width, vy1 * size.height),
        Offset(vx2 * size.width, vy2 * size.height),
        gridPaint,
      );

      // Horizontal
      final hx1 = topLeft.dx + (bottomLeft.dx - topLeft.dx) * t;
      final hy1 = topLeft.dy + (bottomLeft.dy - topLeft.dy) * t;
      final hx2 = topRight.dx + (bottomRight.dx - topRight.dx) * t;
      final hy2 = topRight.dy + (bottomRight.dy - topRight.dy) * t;
      canvas.drawLine(
        Offset(hx1 * size.width, hy1 * size.height),
        Offset(hx2 * size.width, hy2 * size.height),
        gridPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// Small control button.
class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: highlight
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)
              : Colors.grey[900],
          borderRadius: BorderRadius.circular(8),
          border: highlight
              ? Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 1.5,
                )
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: highlight
                  ? Theme.of(context).colorScheme.primary
                  : Colors.white70,
              size: 22,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: highlight
                    ? Theme.of(context).colorScheme.primary
                    : Colors.white70,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

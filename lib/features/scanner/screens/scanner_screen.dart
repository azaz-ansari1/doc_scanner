import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import '../../../core/config/app_config.dart';
import '../../../core/config/router/route_names.dart';
import '../../../core/services/permissions_service.dart';
import '../providers/scanner_provider.dart';

/// Fast, responsive scanner screen.
/// No heavy processing on camera frames — capture is instant.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  CameraController? _cameraController;
  bool _isInitializing = true;
  bool _hasPermission = false;
  String? _error;
  bool _isCapturing = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    setState(() { _isInitializing = true; _error = null; });

    final granted = await PermissionsService.isCameraGranted();
    if (!granted) {
      if (mounted) setState(() { _hasPermission = false; _isInitializing = false; });
      return;
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() { _error = 'No camera found.'; _isInitializing = false; });
        return;
      }

      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      if (mounted) setState(() { _hasPermission = true; _isInitializing = false; });
    } catch (e) {
      if (mounted) setState(() { _error = 'Camera error: $e'; _isInitializing = false; });
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  /// Capture photo — INSTANT, no heavy processing.
  Future<void> _onCapturePressed() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;
    if (_isCapturing) return;

    setState(() => _isCapturing = true);

    try {
      final xFile = await _cameraController!.takePicture();
      final tempDir = await getTemporaryDirectory();
      final fileName = '${AppConfig.imagePrefix}${const Uuid().v4()}.jpg';
      final destPath = p.join(tempDir.path, fileName);
      await File(xFile.path).copy(destPath);

      if (!mounted) return;

      ref.read(scannerProvider.notifier).addImage(destPath);
      final state = ref.read(scannerProvider);

      setState(() => _isCapturing = false);

      // Single page mode: go to crop immediately
      if (!state.isMultiPageMode) {
        context.push('${RouteNames.crop}?path=${Uri.encodeComponent(destPath)}');
      }
      // Multi page mode: stay on scanner, show preview strip
    } catch (e) {
      if (mounted) {
        setState(() => _isCapturing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Capture failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  /// Gallery import.
  Future<void> _onGalleryPressed() async {
    try {
      final result = await FilePicker.pickFiles(type: FileType.image, allowMultiple: true);
      if (result == null || result.files.isEmpty) return;

      final tempDir = await getTemporaryDirectory();
      for (final file in result.files) {
        if (file.path == null) continue;
        final fileName = '${AppConfig.imagePrefix}${const Uuid().v4()}.jpg';
        final destPath = p.join(tempDir.path, fileName);
        await File(file.path!).copy(destPath);
        ref.read(scannerProvider.notifier).addImage(destPath);
      }

      if (!mounted) return;
      final state = ref.read(scannerProvider);
      if (result.files.length == 1 && !state.isMultiPageMode) {
        final lastImage = state.capturedImages.last;
        context.push('${RouteNames.crop}?path=${Uri.encodeComponent(lastImage)}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  /// Flash toggle.
  Future<void> _toggleFlash() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;
    try {
      final newMode = ref.read(scannerProvider).isFlashOn ? FlashMode.off : FlashMode.torch;
      await _cameraController!.setFlashMode(newMode);
      ref.read(scannerProvider.notifier).toggleFlash();
    } catch (_) {}
  }

  /// Done button.
  void _onDonePressed() {
    final state = ref.read(scannerProvider);
    if (!state.hasImages) return;

    if (state.isMultiPageMode && state.pageCount > 1) {
      context.push('/pages-review');
    } else {
      final lastImage = state.capturedImages.last;
      context.push('${RouteNames.crop}?path=${Uri.encodeComponent(lastImage)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scannerState = ref.watch(scannerProvider);

    if (_isInitializing) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_hasPermission || _error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.camera_alt_rounded, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(_error ?? 'Camera permission required', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
              const SizedBox(height: 16),
              FilledButton(onPressed: _initCamera, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      // No AppBar — camera is full screen
      body: Stack(
        children: [
          // Camera preview — FULL SCREEN
          Positioned.fill(
            child: _cameraController != null && _cameraController!.value.isInitialized
                ? FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _cameraController!.value.previewSize!.height,
                      height: _cameraController!.value.previewSize!.width,
                      child: CameraPreview(_cameraController!),
                    ),
                  )
                : Container(color: Colors.grey[900]),
          ),

          // Top controls
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black54, Colors.transparent]),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    // Multi-page indicator
                    if (scannerState.pageCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(16)),
                        child: Text('${scannerState.pageCount} pages', style: const TextStyle(color: Colors.white, fontSize: 14)),
                      ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(
                        scannerState.isFlashOn ? Icons.flash_on : Icons.flash_off,
                        color: scannerState.isFlashOn ? Colors.yellow : Colors.white,
                      ),
                      onPressed: _toggleFlash,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Multi-page toggle
          Positioned(
            top: 100,
            right: 12,
            child: Column(
              children: [
                _SmallButton(
                  icon: scannerState.isMultiPageMode ? Icons.burst_mode : Icons.crop_square,
                  label: scannerState.isMultiPageMode ? 'Multi' : 'Single',
                  active: scannerState.isMultiPageMode,
                  onTap: () => ref.read(scannerProvider.notifier).toggleMultiPage(),
                ),
                const SizedBox(height: 8),
                _SmallButton(
                  icon: Icons.grid_on,
                  label: 'Grid',
                  active: scannerState.isGridVisible,
                  onTap: () => ref.read(scannerProvider.notifier).toggleGrid(),
                ),
              ],
            ),
          ),

          // Grid overlay
          if (scannerState.isGridVisible)
            Positioned.fill(
              child: CustomPaint(painter: _GridPainter()),
            ),

          // Capturing indicator
          if (_isCapturing)
            const Positioned.fill(
              child: ColoredBox(color: Colors.black38, child: Center(child: CircularProgressIndicator(color: Colors.white))),
            ),

          // Bottom controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black87, Colors.transparent]),
              ),
              padding: const EdgeInsets.only(bottom: 40, top: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Preview strip
                  if (scannerState.hasImages)
                    SizedBox(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: scannerState.pageCount,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    File(scannerState.capturedImages[index]),
                                    width: 60,
                                    height: 72,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 2,
                                  right: 2,
                                  child: GestureDetector(
                                    onTap: () => ref.read(scannerProvider.notifier).removeImage(index),
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                                      child: const Icon(Icons.close, size: 12, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Capture buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Gallery
                      _CircleButton(icon: Icons.photo_library, onTap: _onGalleryPressed),

                      // Capture
                      GestureDetector(
                        onTap: _isCapturing ? null : _onCapturePressed,
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                          ),
                          child: Container(
                            margin: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                          ),
                        ),
                      ),

                      // Done
                      scannerState.hasImages
                          ? _CircleButton(
                              icon: Icons.check,
                              onTap: _onDonePressed,
                              backgroundColor: Theme.of(context).colorScheme.primary,
                            )
                          : const SizedBox(width: 56),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Small helper widgets ───

class _SmallButton extends StatelessWidget {
  const _SmallButton({required this.icon, required this.label, required this.active, required this.onTap});
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: active ? Theme.of(context).colorScheme.primary.withOpacity(0.8) : Colors.black54,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap, this.backgroundColor});
  final IconData icon;
  final VoidCallback onTap;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(shape: BoxShape.circle, color: backgroundColor ?? Colors.grey[800]),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white30..strokeWidth = 0.5;
    canvas.drawLine(Offset(size.width / 3, 0), Offset(size.width / 3, size.height), paint);
    canvas.drawLine(Offset(size.width * 2 / 3, 0), Offset(size.width * 2 / 3, size.height), paint);
    canvas.drawLine(Offset(0, size.height / 3), Offset(size.width, size.height / 3), paint);
    canvas.drawLine(Offset(0, size.height * 2 / 3), Offset(size.width, size.height * 2 / 3), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

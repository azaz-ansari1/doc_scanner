import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/config/router/route_names.dart';
import '../models/qr_history.dart';
import '../providers/qr_provider.dart';

/// QR and Barcode scanner screen.
class QRScannerScreen extends ConsumerStatefulWidget {
  const QRScannerScreen({super.key});

  @override
  ConsumerState<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends ConsumerState<QRScannerScreen> {
  MobileScannerController? _controller;
  bool _isProcessing = false;
  String _scanMode = 'qr'; // 'qr' or 'barcode'
  bool _isStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final history = ref.watch(qrHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR / Barcode Scanner'),
        actions: [
          if (history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.history_rounded),
              onPressed: () => context.push(RouteNames.qrHistory),
              tooltip: 'Scan History',
            ),
          IconButton(
            icon: Icon(
              _isStarted ? Icons.pause_rounded : Icons.play_arrow_rounded,
            ),
            onPressed: _toggleScanner,
            tooltip: _isStarted ? 'Pause' : 'Resume',
          ),
        ],
      ),
      body: Column(
        children: [
          // Mode toggle
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'qr',
                  label: Text('QR Code'),
                  icon: Icon(Icons.qr_code_rounded),
                ),
                ButtonSegment(
                  value: 'barcode',
                  label: Text('Barcode'),
                  icon: Icon(Icons.barcode_reader),
                ),
              ],
              selected: {_scanMode},
              onSelectionChanged: (selected) {
                setState(() {
                  _scanMode = selected.first;
                });
                _updateDetection();
              },
            ),
          ),

          // Camera preview with overlay
          Expanded(
            child: Stack(
              children: [
                // Scanner view
                MobileScanner(
                  controller: _controller!,
                  onDetect: _onDetect,
                ),
                
                // Overlay
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                    ),
                    child: Center(
                      child: Container(
                        width: 250,
                        height: 250,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: colorScheme.primary,
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),

                // Scan hint
                Positioned(
                  bottom: 24,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _scanMode == 'qr'
                            ? 'Point camera at QR code'
                            : 'Point camera at barcode',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Recent scans preview
          if (history.isNotEmpty)
            Container(
              height: 80,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recent Scans',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: history.length > 5 ? 5 : history.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final entry = history[index];
                        return _RecentScanChip(
                          content: entry.content,
                          type: entry.type,
                          onTap: () => _showScanResult(entry),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _updateDetection() {
    // Restart detection with new mode
    if (_isStarted) {
      _controller?.stop();
      _controller?.start();
    }
  }

  void _toggleScanner() {
    if (_isStarted) {
      _controller?.stop();
    } else {
      _controller?.start();
    }
    setState(() => _isStarted = !_isStarted);
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;
    if (capture.barcodes.isEmpty) return;

    final barcode = capture.barcodes.first;
    final content = barcode.rawValue ?? '';
    if (content.isEmpty) return;

    setState(() => _isProcessing = true);

    final type = _getBarcodeTypeName(barcode.format);
    final entry = QRHistory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      type: type,
      createdAt: DateTime.now(),
    );

    ref.read(qrHistoryProvider.notifier).addEntry(entry);

    _showScanResult(entry);

    // Reset processing flag after delay
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isProcessing = false);
    });
  }

  String _getBarcodeTypeName(BarcodeFormat format) {
    switch (format) {
      case BarcodeFormat.qrCode:
        return 'QR';
      case BarcodeFormat.ean13:
        return 'EAN-13';
      case BarcodeFormat.ean8:
        return 'EAN-8';
      case BarcodeFormat.upcA:
        return 'UPC-A';
      case BarcodeFormat.upcE:
        return 'UPC-E';
      case BarcodeFormat.code128:
        return 'Code 128';
      case BarcodeFormat.code39:
        return 'Code 39';
      case BarcodeFormat.code93:
        return 'Code 93';
      case BarcodeFormat.itf:
        return 'ITF';
      case BarcodeFormat.codabar:
        return 'Codabar';
      default:
        return 'Unknown';
    }
  }

  void _showScanResult(QRHistory entry) {
    final isUrl = entry.content.startsWith('http://') ||
        entry.content.startsWith('https://');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _scanMode == 'qr'
                        ? Icons.qr_code_rounded
                        : Icons.barcode_reader,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    entry.type,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest
                      .withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SelectableText(
                  entry.content,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _copyToClipboard(entry.content);
                      },
                      icon: const Icon(Icons.copy_rounded),
                      label: const Text('Copy'),
                    ),
                  ),
                  if (isUrl) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _openUrl(entry.content);
                        },
                        icon: const Icon(Icons.open_in_new_rounded),
                        label: const Text('Open'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied to clipboard')),
    );
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

/// Chip showing a recent scan entry.
class _RecentScanChip extends StatelessWidget {
  const _RecentScanChip({
    required this.content,
    required this.type,
    required this.onTap,
  });

  final String content;
  final String type;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: const Icon(Icons.qr_code_rounded, size: 16),
      label: SizedBox(
        width: 120,
        child: Text(
          content,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
      onPressed: onTap,
    );
  }
}

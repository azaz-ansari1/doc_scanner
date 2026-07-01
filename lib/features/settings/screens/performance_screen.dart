import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/performance_monitor.dart';
import '../../../core/utils/thumbnail_cache.dart';

/// Performance monitoring dashboard screen.
class PerformanceScreen extends ConsumerStatefulWidget {
  const PerformanceScreen({super.key});

  @override
  ConsumerState<PerformanceScreen> createState() => _PerformanceScreenState();
}

class _PerformanceScreenState extends ConsumerState<PerformanceScreen> {
  Timer? _refreshTimer;
  Map<String, dynamic> _stats = {};
  int _diskCacheSize = 0;

  @override
  void initState() {
    super.initState();
    PerformanceMonitor.startFrameMonitoring();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _refreshStats(),
    );
    _refreshStats();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _refreshStats() async {
    final stats = PerformanceMonitor.getStats();
    final diskSize = await ThumbnailCache.instance.getDiskCacheSize();
    if (mounted) {
      setState(() {
        _stats = stats;
        _diskCacheSize = diskSize;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refreshStats,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Frame rate card
          _MetricCard(
            icon: Icons.speed_rounded,
            title: 'Frame Rate',
            value: '${_stats['averageFps'] ?? '60.0'} FPS',
            subtitle: 'Average: ${_stats['averageFrameTime'] ?? '16.7'}ms',
            isGood: !(_stats['isJanking'] ?? false),
            colorScheme: colorScheme,
          ),

          const SizedBox(height: AppSpacing.md),

          // Memory status
          _MetricCard(
            icon: Icons.memory_rounded,
            title: 'Memory',
            value: _diskCacheSize > 0
                ? '${(_diskCacheSize / 1024).toStringAsFixed(1)} KB cached'
                : 'No cache',
            subtitle: 'Thumbnail disk cache',
            isGood: true,
            colorScheme: colorScheme,
          ),

          const SizedBox(height: AppSpacing.md),

          // Jank indicator
          _MetricCard(
            icon: (_stats['isJanking'] ?? false)
                ? Icons.warning_rounded
                : Icons.check_circle_rounded,
            title: 'Frame Health',
            value: (_stats['isJanking'] ?? false) ? 'Jank Detected' : 'Smooth',
            subtitle: '${_stats['sampleCount'] ?? 0} frames sampled',
            isGood: !(_stats['isJanking'] ?? false),
            colorScheme: colorScheme,
          ),

          const SizedBox(height: AppSpacing.xl),

          // Performance tips section
          Text(
            'PERFORMANCE TIPS',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _TipTile(
            icon: Icons.local_dining,
            title: 'Lazy Loading',
            description: 'Document lists load 20 items at a time.',
          ),
          _TipTile(
            icon: Icons.cached_rounded,
            title: 'Thumbnail Cache',
            description: 'Up to 50 thumbnails cached in memory + disk.',
          ),
          _TipTile(
            icon: Icons.compress_rounded,
            title: 'Image Compression',
            description: 'Images compressed before PDF generation.',
          ),
          _TipTile(
            icon: Icons.view_comfortable_rounded,
            title: 'Const Constructors',
            description: 'Static widgets use const to reduce rebuilds.',
          ),

          const SizedBox(height: AppSpacing.lg),

          // Clear cache button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _clearCache,
              icon: const Icon(Icons.delete_sweep_rounded),
              label: const Text('Clear Thumbnail Cache'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _clearCache() async {
    await ThumbnailCache.instance.clearAll();
    await _refreshStats();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Cache cleared')));
    }
  }
}

/// Metric display card.
class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.isGood,
    required this.colorScheme,
  });

  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final bool isGood;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: (isGood ? Colors.green : Colors.orange).withAlpha(30),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isGood ? Colors.green : Colors.orange,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isGood ? Colors.green : Colors.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Performance tip tile.
class _TipTile extends StatelessWidget {
  const _TipTile({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 20),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      subtitle: Text(description, style: const TextStyle(fontSize: 12)),
      dense: true,
      contentPadding: EdgeInsets.zero,
    );
  }
}

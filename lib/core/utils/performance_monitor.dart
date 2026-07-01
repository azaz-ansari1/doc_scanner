import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Utility for monitoring app performance metrics.
abstract final class PerformanceMonitor {
  static final Map<String, Stopwatch> _timers = {};
  static final List<_FrameStats> _frameStats = [];
  static bool _isMonitoring = false;

  /// Start timing an operation.
  static void startTimer(String name) {
    final timer = Stopwatch()..start();
    _timers[name] = timer;
  }

  /// Stop timing and return elapsed milliseconds.
  static double stopTimer(String name) {
    final timer = _timers.remove(name);
    if (timer == null) return 0;
    timer.stop();
    final ms = timer.elapsedMilliseconds.toDouble();
    if (kDebugMode) {
      developer.log('⏱ $name: ${ms.toStringAsFixed(1)}ms', name: 'Perf');
    }
    return ms;
  }

  /// Start monitoring frame rates.
  static void startFrameMonitoring() {
    if (_isMonitoring) return;
    _isMonitoring = true;

    SchedulerBinding.instance.addTimingsCallback((timings) {
      for (final timing in timings) {
        final total = timing.totalSpan.inMicroseconds / 1000.0;
        _frameStats.add(_FrameStats(
          totalMs: total,
          timestamp: DateTime.now(),
        ));
        if (_frameStats.length > 120) {
          _frameStats.removeAt(0);
        }
      }
    });
  }

  /// Stop monitoring frame rates.
  static void stopFrameMonitoring() {
    _isMonitoring = false;
  }

  /// Get average FPS over recent frames.
  static double get averageFps {
    if (_frameStats.length < 2) return 60.0;
    final recent = _frameStats.length > 60
        ? _frameStats.sublist(_frameStats.length - 60)
        : _frameStats;
    if (recent.length < 2) return 60.0;

    final totalMs =
        recent.last.timestamp.difference(recent.first.timestamp).inMilliseconds;
    if (totalMs <= 0) return 60.0;

    return (recent.length - 1) / totalMs * 1000;
  }

  /// Get average frame time in milliseconds.
  static double get averageFrameTime {
    if (_frameStats.isEmpty) return 16.67;
    final avg = _frameStats.map((f) => f.totalMs).reduce((a, b) => a + b) /
        _frameStats.length;
    return avg;
  }

  /// Check if frame rate is below threshold.
  static bool get isJanking => averageFrameTime > 20.0;

  /// Get performance stats summary.
  static Map<String, dynamic> getStats() {
    return {
      'averageFps': averageFps.toStringAsFixed(1),
      'averageFrameTime': averageFrameTime.toStringAsFixed(1),
      'isJanking': isJanking,
      'sampleCount': _frameStats.length,
    };
  }

  /// Log a performance summary.
  static void logSummary() {
    if (!kDebugMode) return;
    final stats = getStats();
    developer.log(
      '📊 Perf: ${stats["averageFps"]} FPS, '
      '${stats["averageFrameTime"]}ms avg, '
      'janking: ${stats["isJanking"]}',
      name: 'Perf',
    );
  }
}

class _FrameStats {
  final double totalMs;
  final DateTime timestamp;

  _FrameStats({required this.totalMs, required this.timestamp});
}

import 'package:flutter_test/flutter_test.dart';
import '../../../lib/core/utils/performance_monitor.dart';

void main() {
  group('PerformanceMonitor', () {
    setUp(() {
      // Reset state between tests
      PerformanceMonitor.stopFrameMonitoring();
    });

    test('should start and stop a timer', () {
      PerformanceMonitor.startTimer('test-op');
      // Simulate some work
      int sum = 0;
      for (int i = 0; i < 1000000; i++) {
        sum += i;
      }
      final ms = PerformanceMonitor.stopTimer('test-op');
      expect(ms, greaterThanOrEqualTo(0));
      expect(sum, greaterThan(0));
    });

    test('should return 0 for non-existent timer', () {
      final ms = PerformanceMonitor.stopTimer('nonexistent');
      expect(ms, 0);
    });

    test('should support multiple concurrent timers', () {
      PerformanceMonitor.startTimer('op1');
      PerformanceMonitor.startTimer('op2');

      final ms1 = PerformanceMonitor.stopTimer('op1');
      final ms2 = PerformanceMonitor.stopTimer('op2');

      expect(ms1, greaterThanOrEqualTo(0));
      expect(ms2, greaterThanOrEqualTo(0));
    });

    test('getStats should return a map', () {
      final stats = PerformanceMonitor.getStats();
      expect(stats, isA<Map<String, dynamic>>());
      expect(stats.containsKey('averageFps'), true);
      expect(stats.containsKey('averageFrameTime'), true);
      expect(stats.containsKey('isJanking'), true);
      expect(stats.containsKey('sampleCount'), true);
    });

    test('averageFps should return a number', () {
      final fps = PerformanceMonitor.averageFps;
      expect(fps, isA<double>());
      expect(fps, greaterThan(0));
    });

    test('averageFrameTime should return a number', () {
      final frameTime = PerformanceMonitor.averageFrameTime;
      expect(frameTime, isA<double>());
      expect(frameTime, greaterThan(0));
    });

    test('isJanking should return a boolean', () {
      final janking = PerformanceMonitor.isJanking;
      expect(janking, isA<bool>());
    });

    test('startFrameMonitoring should not throw', () {
      expect(() => PerformanceMonitor.startFrameMonitoring(), returnsNormally);
    });

    test('stopFrameMonitoring should not throw', () {
      expect(() => PerformanceMonitor.stopFrameMonitoring(), returnsNormally);
    });

    test('logSummary should not throw', () {
      expect(() => PerformanceMonitor.logSummary(), returnsNormally);
    });
  });
}

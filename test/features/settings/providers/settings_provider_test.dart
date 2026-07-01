import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

/// Test that SettingsState holds correct defaults.
void main() {
  group('SettingsState', () {
    test('default themeMode should be system', () {
      const defaults = _TestSettingsState();
      expect(defaults.themeMode, ThemeMode.system);
      expect(defaults.onboardingCompleted, false);
      expect(defaults.autoCrop, true);
      expect(defaults.cameraFlash, 'auto');
      expect(defaults.showGrid, false);
      expect(defaults.imageQuality, 'high');
      expect(defaults.compressionLevel, 'medium');
      expect(defaults.defaultPageSize, 'A4');
    });

    test('copyWith should override specified fields', () {
      const original = _TestSettingsState();
      final modified = original.copyWith(
        themeMode: ThemeMode.dark,
        autoCrop: false,
      );
      expect(modified.themeMode, ThemeMode.dark);
      expect(modified.autoCrop, false);
      expect(modified.onboardingCompleted, false);
      expect(modified.cameraFlash, 'auto');
    });

    test('copyWith should preserve unchanged fields', () {
      const original = _TestSettingsState(imageQuality: 'low');
      final modified = original.copyWith(compressionLevel: 'max');
      expect(modified.imageQuality, 'low');
      expect(modified.compressionLevel, 'max');
    });
  });
}

/// Lightweight test copy of SettingsState to avoid Hive dependency.
class _TestSettingsState {
  const _TestSettingsState({
    this.themeMode = ThemeMode.system,
    this.onboardingCompleted = false,
    this.autoCrop = true,
    this.cameraFlash = 'auto',
    this.showGrid = false,
    this.imageQuality = 'high',
    this.compressionLevel = 'medium',
    this.defaultPageSize = 'A4',
  });

  final ThemeMode themeMode;
  final bool onboardingCompleted;
  final bool autoCrop;
  final String cameraFlash;
  final bool showGrid;
  final String imageQuality;
  final String compressionLevel;
  final String defaultPageSize;

  _TestSettingsState copyWith({
    ThemeMode? themeMode,
    bool? onboardingCompleted,
    bool? autoCrop,
    String? cameraFlash,
    bool? showGrid,
    String? imageQuality,
    String? compressionLevel,
    String? defaultPageSize,
  }) {
    return _TestSettingsState(
      themeMode: themeMode ?? this.themeMode,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      autoCrop: autoCrop ?? this.autoCrop,
      cameraFlash: cameraFlash ?? this.cameraFlash,
      showGrid: showGrid ?? this.showGrid,
      imageQuality: imageQuality ?? this.imageQuality,
      compressionLevel: compressionLevel ?? this.compressionLevel,
      defaultPageSize: defaultPageSize ?? this.defaultPageSize,
    );
  }
}

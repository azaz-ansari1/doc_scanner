import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/hive_service.dart';

/// Manages user settings: theme mode, onboarding state, and preferences.
class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState()) {
    _loadFromStorage();
  }

  late Box _box;

  void _loadFromStorage() {
    _box = HiveService.getBox(AppConfig.settingsBox);

    final themeModeStr = _box.get('themeMode', defaultValue: 'system');
    final onboardingCompleted = _box.get(
      'onboardingCompleted',
      defaultValue: false,
    );
    final autoCrop = _box.get('autoCrop', defaultValue: true);
    final cameraFlash = _box.get('cameraFlash', defaultValue: 'auto');
    final showGrid = _box.get('showGrid', defaultValue: false);
    final imageQuality = _box.get('imageQuality', defaultValue: 'high');
    final compressionLevel = _box.get(
      'compressionLevel',
      defaultValue: 'medium',
    );
    final defaultPageSize = _box.get('defaultPageSize', defaultValue: 'A4');

    state = SettingsState(
      themeMode: _parseThemeMode(themeModeStr),
      onboardingCompleted: onboardingCompleted,
      autoCrop: autoCrop,
      cameraFlash: cameraFlash,
      showGrid: showGrid,
      imageQuality: imageQuality,
      compressionLevel: compressionLevel,
      defaultPageSize: defaultPageSize,
    );
  }

  ThemeMode _parseThemeMode(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  /// Updates the theme mode and persists to storage.
  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _box.put('themeMode', _themeModeToString(mode));
  }

  /// Marks onboarding as completed and persists to storage.
  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingCompleted: true);
    await _box.put('onboardingCompleted', true);
  }

  /// Updates auto crop setting.
  Future<void> setAutoCrop(bool value) async {
    state = state.copyWith(autoCrop: value);
    await _box.put('autoCrop', value);
  }

  /// Updates camera flash setting.
  Future<void> setCameraFlash(String value) async {
    state = state.copyWith(cameraFlash: value);
    await _box.put('cameraFlash', value);
  }

  /// Updates show grid setting.
  Future<void> setShowGrid(bool value) async {
    state = state.copyWith(showGrid: value);
    await _box.put('showGrid', value);
  }

  /// Updates image quality setting.
  Future<void> setImageQuality(String value) async {
    state = state.copyWith(imageQuality: value);
    await _box.put('imageQuality', value);
  }

  /// Updates compression level setting.
  Future<void> setCompressionLevel(String value) async {
    state = state.copyWith(compressionLevel: value);
    await _box.put('compressionLevel', value);
  }

  /// Updates default page size setting.
  Future<void> setDefaultPageSize(String value) async {
    state = state.copyWith(defaultPageSize: value);
    await _box.put('defaultPageSize', value);
  }
}

/// Immutable state for user settings.
class SettingsState {
  const SettingsState({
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

  SettingsState copyWith({
    ThemeMode? themeMode,
    bool? onboardingCompleted,
    bool? autoCrop,
    String? cameraFlash,
    bool? showGrid,
    String? imageQuality,
    String? compressionLevel,
    String? defaultPageSize,
  }) {
    return SettingsState(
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

/// Riverpod provider for settings state.
final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) {
    return SettingsNotifier();
  },
);

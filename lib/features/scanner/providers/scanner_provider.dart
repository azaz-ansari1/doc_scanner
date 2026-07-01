import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

/// Manages scanner/capture state during a scan session.
class ScannerState {
  const ScannerState({
    this.capturedImages = const [],
    this.currentPage = 0,
    this.isFlashOn = false,
    this.isGridVisible = false,
    this.isMultiPageMode = false,
  });

  final List<String> capturedImages;
  final int currentPage;
  final bool isFlashOn;
  final bool isGridVisible;
  final bool isMultiPageMode;

  int get pageCount => capturedImages.length;
  bool get hasImages => capturedImages.isNotEmpty;

  ScannerState copyWith({
    List<String>? capturedImages,
    int? currentPage,
    bool? isFlashOn,
    bool? isGridVisible,
    bool? isMultiPageMode,
  }) {
    return ScannerState(
      capturedImages: capturedImages ?? this.capturedImages,
      currentPage: currentPage ?? this.currentPage,
      isFlashOn: isFlashOn ?? this.isFlashOn,
      isGridVisible: isGridVisible ?? this.isGridVisible,
      isMultiPageMode: isMultiPageMode ?? this.isMultiPageMode,
    );
  }
}

/// Notifier managing scanner session state.
class ScannerNotifier extends StateNotifier<ScannerState> {
  ScannerNotifier() : super(const ScannerState());

  /// Add a captured image path.
  void addImage(String path) {
    state = state.copyWith(
      capturedImages: [...state.capturedImages, path],
      currentPage: state.capturedImages.length,
    );
  }

  /// Remove an image by index.
  void removeImage(int index) {
    final newList = List<String>.from(state.capturedImages)..removeAt(index);
    final newPage = newList.isEmpty
        ? 0
        : state.currentPage.clamp(0, newList.length - 1);
    state = state.copyWith(
      capturedImages: newList,
      currentPage: newPage,
    );
  }

  /// Reorder images.
  void reorderImages(int oldIndex, int newIndex) {
    final newList = List<String>.from(state.capturedImages);
    final item = newList.removeAt(oldIndex);
    newList.insert(newIndex, item);
    state = state.copyWith(capturedImages: newList);
  }

  /// Set current page index.
  void setCurrentPage(int index) {
    state = state.copyWith(currentPage: index);
  }

  /// Toggle flash.
  void toggleFlash() {
    state = state.copyWith(isFlashOn: !state.isFlashOn);
  }

  /// Toggle grid visibility.
  void toggleGrid() {
    state = state.copyWith(isGridVisible: !state.isGridVisible);
  }

  /// Toggle multi-page mode.
  void toggleMultiPage() {
    state = state.copyWith(isMultiPageMode: !state.isMultiPageMode);
  }

  /// Update the entire images list (for replacing cropped images).
  void updateImages(List<String> images) {
    state = state.copyWith(capturedImages: images);
  }

  /// Clear all captured images.
  void clearAll() {
    state = const ScannerState();
  }

  /// Reset scanner state.
  void reset() {
    state = const ScannerState();
  }
}

/// Provider for scanner state.
final scannerProvider = StateNotifierProvider<ScannerNotifier, ScannerState>((
  ref,
) {
  return ScannerNotifier();
});

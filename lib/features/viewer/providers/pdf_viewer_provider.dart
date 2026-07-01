import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

/// State for PDF viewer.
class PdfViewerState {
  const PdfViewerState({
    this.currentPage = 0,
    this.totalPages = 1,
    this.zoomLevel = 1.0,
    this.isLoading = true,
    this.error,
  });

  final int currentPage;
  final int totalPages;
  final double zoomLevel;
  final bool isLoading;
  final String? error;

  PdfViewerState copyWith({
    int? currentPage,
    int? totalPages,
    double? zoomLevel,
    bool? isLoading,
    String? error,
  }) {
    return PdfViewerState(
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      zoomLevel: zoomLevel ?? this.zoomLevel,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notifier managing PDF viewer state.
class PdfViewerNotifier extends StateNotifier<PdfViewerState> {
  PdfViewerNotifier() : super(const PdfViewerState());

  void setPage(int page) {
    state = state.copyWith(currentPage: page);
  }

  void setTotalPages(int total) {
    state = state.copyWith(totalPages: total);
  }

  void setZoom(double zoom) {
    state = state.copyWith(zoomLevel: zoom.clamp(0.5, 3.0));
  }

  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading);
  }

  void setError(String error) {
    state = state.copyWith(error: error, isLoading: false);
  }
}

/// Provider for PDF viewer state.
final pdfViewerProvider =
    StateNotifierProvider<PdfViewerNotifier, PdfViewerState>((ref) {
  return PdfViewerNotifier();
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/qr_history.dart';
import '../repositories/qr_repository.dart';

/// Notifier managing QR/barcode scan history state.
class QRHistoryNotifier extends StateNotifier<List<QRHistory>> {
  QRHistoryNotifier() : super([]) {
    loadHistory();
  }

  final _repo = QRRepository();

  /// Load all scan history.
  void loadHistory() {
    state = _repo.getAll();
  }

  /// Save a new scan entry.
  Future<void> addEntry(QRHistory entry) async {
    await _repo.save(entry);
    loadHistory();
  }

  /// Delete a scan entry.
  Future<void> deleteEntry(String id) async {
    await _repo.delete(id);
    loadHistory();
  }

  /// Clear all scan history.
  Future<void> clearHistory() async {
    await _repo.clearAll();
    state = [];
  }
}

/// Provider for scan history.
final qrHistoryProvider =
    StateNotifierProvider<QRHistoryNotifier, List<QRHistory>>((ref) {
  return QRHistoryNotifier();
});

import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/hive_service.dart';
import '../models/qr_history.dart';

/// Repository for managing QR/barcode scan history in Hive.
class QRRepository {
  late final Box _box;

  QRRepository() {
    _box = HiveService.getBox(AppConfig.qrHistoryBox);
  }

  /// Get all scan history entries, newest first.
  List<QRHistory> getAll() {
    return _box.values
        .map((e) => QRHistory.fromMap(e as Map<dynamic, dynamic>))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Save a new scan entry.
  Future<void> save(QRHistory entry) async {
    await _box.put(entry.id, entry.toMap());
  }

  /// Delete a scan entry.
  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  /// Clear all scan history.
  Future<void> clearAll() async {
    await _box.clear();
  }
}

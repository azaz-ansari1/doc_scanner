import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/hive_service.dart';
import '../../../core/models/folder.dart';

/// Repository for managing folder data in Hive.
class FolderRepository {
  late final Box _box;

  FolderRepository() {
    _box = HiveService.getBox(AppConfig.foldersBox);
  }

  /// Get all folders sorted by name.
  List<Folder> getAllFolders() {
    return _box.values
        .map((e) => Folder.fromMap(e as Map<dynamic, dynamic>))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  /// Get a folder by ID.
  Folder? getFolderById(String id) {
    final data = _box.get(id);
    if (data == null) return null;
    return Folder.fromMap(data as Map<dynamic, dynamic>);
  }

  /// Save a folder.
  Future<void> saveFolder(Folder folder) async {
    await _box.put(folder.id, folder.toMap());
  }

  /// Update a folder.
  Future<void> updateFolder(Folder folder) async {
    await _box.put(folder.id, folder.toMap());
  }

  /// Delete a folder.
  Future<void> deleteFolder(String id) async {
    await _box.delete(id);
  }

  /// Search folders by name.
  List<Folder> searchFolders(String query) {
    if (query.isEmpty) return getAllFolders();
    final lowerQuery = query.toLowerCase();
    return getAllFolders()
        .where((folder) => folder.name.toLowerCase().contains(lowerQuery))
        .toList();
  }
}

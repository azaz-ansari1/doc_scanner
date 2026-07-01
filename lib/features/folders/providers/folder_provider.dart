import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';
import '../../../core/models/folder.dart';
import '../../documents/repositories/folder_repository.dart';

const _uuid = Uuid();

/// Notifier managing folder state with full CRUD.
class FolderListNotifier extends StateNotifier<List<Folder>> {
  FolderListNotifier() : super([]) {
    loadFolders();
  }

  final _repo = FolderRepository();

  /// Load all folders.
  void loadFolders() {
    state = _repo.getAllFolders();
  }

  /// Create a new folder.
  Future<void> createFolder(String name, {int color = 0xFF2563EB}) async {
    final folder = Folder(
      id: _uuid.v4(),
      name: name,
      color: color,
      createdAt: DateTime.now(),
    );
    await _repo.saveFolder(folder);
    loadFolders();
  }

  /// Update a folder.
  Future<void> updateFolder(Folder folder) async {
    await _repo.updateFolder(folder);
    loadFolders();
  }

  /// Delete a folder.
  Future<void> deleteFolder(String id) async {
    await _repo.deleteFolder(id);
    loadFolders();
  }

  /// Rename a folder.
  Future<void> renameFolder(String id, String newName) async {
    final folder = _repo.getFolderById(id);
    if (folder != null) {
      await _repo.updateFolder(folder.copyWith(name: newName));
      loadFolders();
    }
  }

  /// Change folder color.
  Future<void> changeFolderColor(String id, int color) async {
    final folder = _repo.getFolderById(id);
    if (folder != null) {
      await _repo.updateFolder(folder.copyWith(color: color));
      loadFolders();
    }
  }
}

/// Provider for the folder list.
final folderListProvider =
    StateNotifierProvider<FolderListNotifier, List<Folder>>((ref) {
  return FolderListNotifier();
});

/// Predefined folder colors.
const folderColors = [
  0xFF2563EB, // Blue
  0xFF16A34A, // Green
  0xFFDC2626, // Red
  0xFFF59E0B, // Amber
  0xFF9333EA, // Purple
  0xFFEC4899, // Pink
  0xFF14B8A6, // Teal
  0xFFF97316, // Orange
  0xFF6366F1, // Indigo
  0xFF8B5CF6, // Violet
  0xFF06B6D4, // Cyan
  0xFF84CC16, // Lime
];

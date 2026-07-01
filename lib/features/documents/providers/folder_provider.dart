import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../core/models/folder.dart';
import '../repositories/folder_repository.dart';

/// Notifier managing folder state.
class FolderNotifier extends StateNotifier<List<Folder>> {
  FolderNotifier() : super([]) {
    loadFolders();
  }

  final _repo = FolderRepository();

  /// Load all folders.
  void loadFolders() {
    state = _repo.getAllFolders();
  }

  /// Save a new folder.
  Future<void> saveFolder(Folder folder) async {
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
final folderProvider = StateNotifierProvider<FolderNotifier, List<Folder>>((
  ref,
) {
  return FolderNotifier();
});

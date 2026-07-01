import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../core/models/document.dart';
import '../repositories/document_repository.dart';

/// Notifier managing document state.
class DocumentNotifier extends StateNotifier<List<Document>> {
  DocumentNotifier() : super([]) {
    loadDocuments();
  }

  final _repo = DocumentRepository();

  /// Load all non-deleted documents.
  void loadDocuments() {
    state = _repo.getAllDocuments();
  }

  /// Get recent documents.
  List<Document> get recentDocuments => _repo.getRecentDocuments(limit: 10);

  /// Get favorite documents.
  List<Document> get favoriteDocuments => _repo.getFavoriteDocuments();

  /// Get documents by folder.
  List<Document> getDocumentsByFolder(String folderId) =>
      _repo.getDocumentsByFolder(folderId);

  /// Search documents by title.
  List<Document> searchDocuments(String query) => _repo.searchDocuments(query);

  /// Save a new document.
  Future<void> saveDocument(Document document) async {
    await _repo.saveDocument(document);
    loadDocuments();
  }

  /// Delete a document (soft delete).
  Future<void> deleteDocument(String id) async {
    await _repo.deleteDocument(id);
    loadDocuments();
  }

  /// Toggle favorite status.
  Future<void> toggleFavorite(String id) async {
    await _repo.toggleFavorite(id);
    loadDocuments();
  }

  /// Rename a document.
  Future<void> renameDocument(String id, String newTitle) async {
    final doc = _repo.getDocumentById(id);
    if (doc != null) {
      await _repo.updateDocument(
        doc.copyWith(title: newTitle, updatedAt: DateTime.now()),
      );
      loadDocuments();
    }
  }

  /// Move a document to a folder (or unassign if folderId is null).
  Future<void> moveToFolder(String docId, String? folderId) async {
    await _repo.updateDocumentFolder(docId, folderId);
    loadDocuments();
  }

  /// Get total storage used.
  int get totalStorageUsed => _repo.getTotalStorageUsed();

  /// Get all soft-deleted documents (trash).
  List<Document> get deletedDocuments => _repo.getDeletedDocuments();

  /// Restore a deleted document.
  Future<void> restoreDocument(String id) async {
    await _repo.restoreDocument(id);
    loadDocuments();
  }

  /// Permanently delete a document.
  Future<void> permanentDeleteDocument(String id) async {
    await _repo.permanentDeleteDocument(id);
    loadDocuments();
  }
}

/// Provider for the document list.
final documentProvider =
    StateNotifierProvider<DocumentNotifier, List<Document>>((ref) {
      return DocumentNotifier();
    });

/// Provider for recent documents.
final recentDocumentsProvider = Provider<List<Document>>((ref) {
  final docs = ref.watch(documentProvider);
  return docs.length > 10 ? docs.sublist(0, 10) : docs;
});

/// Provider for favorite documents.
final favoriteDocumentsProvider = Provider<List<Document>>((ref) {
  final docs = ref.watch(documentProvider);
  return docs.where((doc) => doc.favorite).toList();
});

/// Provider for search results.
final documentSearchProvider = Provider.family<List<Document>, String>((
  ref,
  query,
) {
  final notifier = ref.read(documentProvider.notifier);
  return notifier.searchDocuments(query);
});

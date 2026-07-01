import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/hive_service.dart';
import '../../../core/models/document.dart';

/// Repository for managing document data in Hive.
class DocumentRepository {
  late final Box _box;

  DocumentRepository() {
    _box = HiveService.getBox(AppConfig.documentsBox);
  }

  /// Get all documents that are not deleted.
  List<Document> getAllDocuments() {
    return _box.values
        .map((e) => Document.fromMap(e as Map<dynamic, dynamic>))
        .where((doc) => !doc.isDeleted)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Get recent documents (last 20).
  List<Document> getRecentDocuments({int limit = 20}) {
    final docs = getAllDocuments();
    return docs.length > limit ? docs.sublist(0, limit) : docs;
  }

  /// Get favorite documents.
  List<Document> getFavoriteDocuments() {
    return getAllDocuments().where((doc) => doc.favorite).toList();
  }

  /// Get documents in a specific folder.
  List<Document> getDocumentsByFolder(String folderId) {
    return getAllDocuments()
        .where((doc) => doc.folderId == folderId)
        .toList();
  }

  /// Get a document by ID.
  Document? getDocumentById(String id) {
    final data = _box.get(id);
    if (data == null) return null;
    return Document.fromMap(data as Map<dynamic, dynamic>);
  }

  /// Save a document.
  Future<void> saveDocument(Document document) async {
    await _box.put(document.id, document.toMap());
  }

  /// Update a document.
  Future<void> updateDocument(Document document) async {
    await _box.put(document.id, document.toMap());
  }

  /// Delete a document (soft delete).
  Future<void> deleteDocument(String id) async {
    final doc = getDocumentById(id);
    if (doc != null) {
      await _box.put(id, doc.copyWith(isDeleted: true).toMap());
    }
  }

  /// Get all soft-deleted documents (trash).
  List<Document> getDeletedDocuments() {
    return _box.values
        .map((e) => Document.fromMap(e as Map<dynamic, dynamic>))
        .where((doc) => doc.isDeleted)
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  /// Restore a soft-deleted document.
  Future<void> restoreDocument(String id) async {
    final doc = getDocumentById(id);
    if (doc != null) {
      await _box.put(id, doc.copyWith(isDeleted: false).toMap());
    }
  }

  /// Permanently delete a document.
  Future<void> permanentDeleteDocument(String id) async {
    await _box.delete(id);
  }

  /// Toggle favorite status.
  Future<void> toggleFavorite(String id) async {
    final doc = getDocumentById(id);
    if (doc != null) {
      await _box.put(id, doc.copyWith(favorite: !doc.favorite).toMap());
    }
  }

  /// Search documents by title.
  List<Document> searchDocuments(String query) {
    if (query.isEmpty) return getAllDocuments();
    final lowerQuery = query.toLowerCase();
    return getAllDocuments()
        .where((doc) => doc.title.toLowerCase().contains(lowerQuery))
        .toList();
  }

  /// Update a document's folder assignment.
  Future<void> updateDocumentFolder(String id, String? folderId) async {
    final doc = getDocumentById(id);
    if (doc != null) {
      await _box.put(id, doc.copyWith(folderId: folderId).toMap());
    }
  }

  /// Get total storage used by all documents.
  int getTotalStorageUsed() {
    return getAllDocuments().fold(0, (sum, doc) => sum + doc.fileSize);
  }
}

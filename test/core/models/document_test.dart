import 'package:flutter_test/flutter_test.dart';
import '../../../lib/core/models/document.dart';

void main() {
  group('Document Model', () {
    late Document document;

    setUp(() {
      document = Document(
        id: 'test-id-1',
        title: 'Test Document',
        filePath: '/path/to/file.pdf',
        thumbnailPath: '/path/to/thumb.jpg',
        folderId: 'folder-1',
        pageCount: 5,
        fileSize: 1024000,
        createdAt: DateTime(2024, 1, 15),
        updatedAt: DateTime(2024, 1, 20),
        favorite: true,
        isDeleted: false,
      );
    });

    test('should create document with all fields', () {
      expect(document.id, 'test-id-1');
      expect(document.title, 'Test Document');
      expect(document.filePath, '/path/to/file.pdf');
      expect(document.thumbnailPath, '/path/to/thumb.jpg');
      expect(document.folderId, 'folder-1');
      expect(document.pageCount, 5);
      expect(document.fileSize, 1024000);
      expect(document.favorite, true);
      expect(document.isDeleted, false);
    });

    test('should create document with default values', () {
      final doc = Document(
        id: 'id',
        title: 'Title',
        filePath: '/path',
        thumbnailPath: '/thumb',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      expect(doc.folderId, isNull);
      expect(doc.pageCount, 1);
      expect(doc.fileSize, 0);
      expect(doc.favorite, false);
      expect(doc.isDeleted, false);
    });

    test('copyWith should override specified fields', () {
      final copied = document.copyWith(
        title: 'New Title',
        favorite: false,
      );
      expect(copied.title, 'New Title');
      expect(copied.favorite, false);
      expect(copied.id, document.id);
      expect(copied.filePath, document.filePath);
    });

    test('copyWith should return new instance', () {
      final copied = document.copyWith(title: 'New');
      expect(identical(document, copied), isFalse);
    });

    test('toMap should serialize correctly', () {
      final map = document.toMap();
      expect(map['id'], 'test-id-1');
      expect(map['title'], 'Test Document');
      expect(map['filePath'], '/path/to/file.pdf');
      expect(map['pageCount'], 5);
      expect(map['fileSize'], 1024000);
      expect(map['favorite'], true);
      expect(map['isDeleted'], false);
      expect(map['createdAt'], isA<String>());
      expect(map['updatedAt'], isA<String>());
    });

    test('fromMap should deserialize correctly', () {
      final map = document.toMap();
      final restored = Document.fromMap(map);
      expect(restored.id, document.id);
      expect(restored.title, document.title);
      expect(restored.filePath, document.filePath);
      expect(restored.pageCount, document.pageCount);
      expect(restored.fileSize, document.fileSize);
      expect(restored.favorite, document.favorite);
      expect(restored.isDeleted, document.isDeleted);
    });

    test('fromMap should handle missing fields with defaults', () {
      final map = <String, dynamic>{};
      final doc = Document.fromMap(map);
      expect(doc.id, '');
      expect(doc.title, '');
      expect(doc.pageCount, 1);
      expect(doc.fileSize, 0);
      expect(doc.favorite, false);
      expect(doc.isDeleted, false);
    });

    test('fileSizeFormatted should format bytes', () {
      final bDoc = document.copyWith(fileSize: 500);
      expect(bDoc.fileSizeFormatted, '500 B');
    });

    test('fileSizeFormatted should format kilobytes', () {
      final kbDoc = document.copyWith(fileSize: 1536);
      expect(kbDoc.fileSizeFormatted, '1.5 KB');
    });

    test('fileSizeFormatted should format megabytes', () {
      final mbDoc = document.copyWith(fileSize: 2097152);
      expect(mbDoc.fileSizeFormatted, '2.0 MB');
    });
  });
}

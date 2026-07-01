import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../lib/core/models/folder.dart';

void main() {
  group('Folder Model', () {
    late Folder folder;

    setUp(() {
      folder = Folder(
        id: 'folder-1',
        name: 'Work Documents',
        color: 0xFF2196F3,
        createdAt: DateTime(2024, 1, 15),
      );
    });

    test('should create folder with all fields', () {
      expect(folder.id, 'folder-1');
      expect(folder.name, 'Work Documents');
      expect(folder.color, 0xFF2196F3);
    });

    test('folderColor should return correct Color', () {
      final color = folder.folderColor;
      expect(color, isA<Color>());
      expect(color.value, 0xFF2196F3);
    });

    test('copyWith should override specified fields', () {
      final copied = folder.copyWith(
        name: 'Personal',
        color: 0xFF4CAF50,
      );
      expect(copied.name, 'Personal');
      expect(copied.color, 0xFF4CAF50);
      expect(copied.id, folder.id);
    });

    test('toMap should serialize correctly', () {
      final map = folder.toMap();
      expect(map['id'], 'folder-1');
      expect(map['name'], 'Work Documents');
      expect(map['color'], 0xFF2196F3);
      expect(map['createdAt'], isA<String>());
    });

    test('fromMap should deserialize correctly', () {
      final map = folder.toMap();
      final restored = Folder.fromMap(map);
      expect(restored.id, folder.id);
      expect(restored.name, folder.name);
      expect(restored.color, folder.color);
    });

    test('fromMap should handle missing fields with defaults', () {
      final map = <String, dynamic>{};
      final f = Folder.fromMap(map);
      expect(f.id, '');
      expect(f.name, '');
      expect(f.color, 0xFF9E9E9E);
    });
  });
}

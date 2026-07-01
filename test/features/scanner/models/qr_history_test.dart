import 'package:flutter_test/flutter_test.dart';
import '../../../../lib/features/scanner/models/qr_history.dart';

void main() {
  group('QRHistory Model', () {
    late QRHistory entry;

    setUp(() {
      entry = QRHistory(
        id: 'qr-1',
        content: 'https://example.com',
        type: 'QR',
        createdAt: DateTime(2024, 6, 15, 10, 30),
      );
    });

    test('should create entry with all fields', () {
      expect(entry.id, 'qr-1');
      expect(entry.content, 'https://example.com');
      expect(entry.type, 'QR');
      expect(entry.createdAt, DateTime(2024, 6, 15, 10, 30));
    });

    test('copyWith should override specified fields', () {
      final copied = entry.copyWith(
        content: 'https://new.com',
        type: 'EAN-13',
      );
      expect(copied.content, 'https://new.com');
      expect(copied.type, 'EAN-13');
      expect(copied.id, entry.id);
    });

    test('toMap should serialize correctly', () {
      final map = entry.toMap();
      expect(map['id'], 'qr-1');
      expect(map['content'], 'https://example.com');
      expect(map['type'], 'QR');
      expect(map['createdAt'], isA<String>());
    });

    test('fromMap should deserialize correctly', () {
      final map = entry.toMap();
      final restored = QRHistory.fromMap(map);
      expect(restored.id, entry.id);
      expect(restored.content, entry.content);
      expect(restored.type, entry.type);
    });

    test('fromMap should handle missing fields with defaults', () {
      final map = <String, dynamic>{};
      final e = QRHistory.fromMap(map);
      expect(e.id, '');
      expect(e.content, '');
      expect(e.type, 'QR');
    });

    test('fromMap should handle barcode types', () {
      final types = ['EAN-13', 'UPC-A', 'Code 128', 'ISBN', 'QR'];
      for (final type in types) {
        final e = QRHistory(
          id: '1',
          content: 'test',
          type: type,
          createdAt: DateTime.now(),
        );
        final map = e.toMap();
        final restored = QRHistory.fromMap(map);
        expect(restored.type, type);
      }
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import '../../../lib/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('should have correct app name', () {
      expect(AppConfig.appName, 'Doc Scanner');
    });

    test('should have correct tagline', () {
      expect(AppConfig.appTagline, 'Scan. Edit. Organize. Anywhere.');
    });

    test('should have file prefix constants', () {
      expect(AppConfig.pdfPrefix, 'DOC_');
      expect(AppConfig.thumbnailPrefix, 'THUMB_');
      expect(AppConfig.imagePrefix, 'IMG_');
      expect(AppConfig.tempPrefix, 'TEMP_');
    });

    test('should have limits', () {
      expect(AppConfig.maxDocumentTitleLength, 120);
      expect(AppConfig.maxFolderNameLength, 40);
      expect(AppConfig.maxPageCount, 500);
      expect(AppConfig.maxRecentItems, 20);
    });

    test('should have all Hive box names', () {
      expect(AppConfig.documentsBox, 'documents');
      expect(AppConfig.foldersBox, 'folders');
      expect(AppConfig.settingsBox, 'settings');
      expect(AppConfig.favoritesBox, 'favorites');
      expect(AppConfig.recentBox, 'recent');
      expect(AppConfig.trashBox, 'trash');
      expect(AppConfig.qrHistoryBox, 'qr_history');
      expect(AppConfig.appBox, 'app');
    });

    test('Hive box names should be unique', () {
      final boxes = [
        AppConfig.documentsBox,
        AppConfig.foldersBox,
        AppConfig.settingsBox,
        AppConfig.favoritesBox,
        AppConfig.recentBox,
        AppConfig.trashBox,
        AppConfig.qrHistoryBox,
        AppConfig.appBox,
      ];
      final unique = boxes.toSet();
      expect(unique.length, boxes.length, reason: 'Duplicate box names found');
    });

    test('file prefixes should be unique', () {
      final prefixes = [
        AppConfig.pdfPrefix,
        AppConfig.thumbnailPrefix,
        AppConfig.imagePrefix,
        AppConfig.tempPrefix,
      ];
      final unique = prefixes.toSet();
      expect(unique.length, prefixes.length, reason: 'Duplicate prefixes found');
    });
  });
}

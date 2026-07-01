/// Application-wide configuration constants.
abstract final class AppConfig {
  static const String appName = 'Doc Scanner';
  static const String appTagline = 'Scan. Edit. Organize. Anywhere.';

  // File naming
  static const String pdfPrefix = 'DOC_';
  static const String thumbnailPrefix = 'THUMB_';
  static const String imagePrefix = 'IMG_';
  static const String tempPrefix = 'TEMP_';
  static const String fileNameDateFormat = 'yyyyMMdd_HHmmss';

  // Limits
  static const int maxDocumentTitleLength = 120;
  static const int maxFolderNameLength = 40;
  static const int maxPageCount = 500;
  static const int maxRecentItems = 20;

  // Hive Box Names
  static const String documentsBox = 'documents';
  static const String foldersBox = 'folders';
  static const String settingsBox = 'settings';
  static const String favoritesBox = 'favorites';
  static const String recentBox = 'recent';
  static const String trashBox = 'trash';
  static const String qrHistoryBox = 'qr_history';
  static const String appBox = 'app';
}

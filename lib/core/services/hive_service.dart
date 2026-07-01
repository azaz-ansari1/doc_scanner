import 'package:hive_flutter/hive_flutter.dart';
import '../config/app_config.dart';

/// Service responsible for initializing and providing access to Hive boxes.
abstract final class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();

    // Open all required boxes
    await Future.wait([
      Hive.openBox(AppConfig.documentsBox),
      Hive.openBox(AppConfig.foldersBox),
      Hive.openBox(AppConfig.settingsBox),
      Hive.openBox(AppConfig.favoritesBox),
      Hive.openBox(AppConfig.recentBox),
      Hive.openBox(AppConfig.trashBox),
      Hive.openBox(AppConfig.qrHistoryBox),
      Hive.openBox(AppConfig.appBox),
      Hive.openBox('search_recent'),
      Hive.openBox('pdf_annotations'),
    ]);
  }

  /// Returns the specified Hive box.
  static Box getBox(String boxName) => Hive.box(boxName);
}

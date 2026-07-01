import 'package:permission_handler/permission_handler.dart';

/// Service responsible for requesting and checking device permissions.
abstract final class PermissionsService {
  /// Checks if camera permission is granted.
  static Future<bool> isCameraGranted() async =>
      await Permission.camera.status.isGranted;

  /// Checks if storage/media permission is granted.
  static Future<bool> isStorageGranted() async {
    if (await Permission.photos.status.isGranted) return true;
    if (await Permission.storage.status.isGranted) return true;
    return false;
  }

  /// Requests camera permission.
  static Future<bool> requestCamera() async =>
      await Permission.camera.request().isGranted;

  /// Requests storage/media permission.
  static Future<bool> requestStorage() async {
    // Try photos first (Android 13+), fall back to storage
    var status = await Permission.photos.request();
    if (status.isGranted) return true;

    status = await Permission.storage.request();
    return status.isGranted;
  }

  /// Requests all required permissions for scanning.
  /// Returns true only if all essential permissions are granted.
  static Future<bool> requestAll() async {
    final camera = await requestCamera();
    final storage = await requestStorage();
    return camera && storage;
  }

  /// Checks if camera permission is permanently denied.
  static Future<bool> isCameraPermanentlyDenied() async =>
      await Permission.camera.status.isPermanentlyDenied;

  /// Checks if storage permission is permanently denied.
  static Future<bool> isStoragePermanentlyDenied() async {
    if (await Permission.photos.status.isPermanentlyDenied) return true;
    if (await Permission.storage.status.isPermanentlyDenied) return true;
    return false;
  }

  /// Opens the app settings page.
  static Future<bool> openSettings() async => await openAppSettings();
}

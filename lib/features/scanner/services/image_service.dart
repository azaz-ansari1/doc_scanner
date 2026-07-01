import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import '../../../core/config/app_config.dart';
import 'fast_enhancer.dart';

/// Service for image processing operations.
class ImageService {
  static const _uuid = Uuid();

  /// Get the temp directory for temporary images.
  static Future<String> getTempPath() async {
    final directory = await getTemporaryDirectory();
    final tempPath = p.join(directory.path, 'doc_scanner_temp');
    final dir = Directory(tempPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return tempPath;
  }

  /// Save a temporary image and return its path.
  static Future<String> saveTempImage(List<int> imageBytes) async {
    final tempPath = await getTempPath();
    final fileName = '${AppConfig.tempPrefix}${_uuid.v4()}.jpg';
    final filePath = p.join(tempPath, fileName);
    final file = File(filePath);
    await file.writeAsBytes(imageBytes);
    return filePath;
  }

  /// Delete a temporary file.
  static Future<void> deleteTempFile(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Clear all temporary files.
  static Future<void> clearTempFiles() async {
    final tempPath = await getTempPath();
    final dir = Directory(tempPath);
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  /// Compress an image file.
  static Future<String> compressImage(
    String inputPath, {
    int quality = 85,
    int? maxWidth,
    int? maxHeight,
  }) async {
    final file = File(inputPath);
    if (!await file.exists()) return inputPath;

    final bytes = await file.readAsBytes();
    var image = img.decodeImage(bytes);
    if (image == null) return inputPath;

    // Resize if needed
    if (maxWidth != null && image.width > maxWidth) {
      image = img.copyResize(image, width: maxWidth);
    }
    if (maxHeight != null && image.height > maxHeight) {
      image = img.copyResize(image, height: maxHeight);
    }

    // Compress and save
    final compressedBytes = img.encodeJpg(image, quality: quality);
    final tempPath = await getTempPath();
    final fileName = '${AppConfig.tempPrefix}${_uuid.v4()}.jpg';
    final outputPath = p.join(tempPath, fileName);
    await File(outputPath).writeAsBytes(compressedBytes);

    return outputPath;
  }

  /// Apply a filter to an image.
  static Future<String> applyFilter(
    String inputPath, {
    required ImageFilterType filter,
    double brightness = 0,
    double contrast = 1,
  }) async {
    final file = File(inputPath);
    if (!await file.exists()) return inputPath;

    final bytes = await file.readAsBytes();
    var image = img.decodeImage(bytes);
    if (image == null) return inputPath;

    // Apply filter
    switch (filter) {
      case ImageFilterType.original:
        break;
      case ImageFilterType.color:
        image = img.adjustColor(image, saturation: 1.3);
        break;
      case ImageFilterType.magicColor:
        image = img.adjustColor(image, saturation: 1.5, contrast: 1.2);
        break;
      case ImageFilterType.blackAndWhite:
        image = img.grayscale(image);
        image = img.adjustColor(image, contrast: 1.5);
        break;
      case ImageFilterType.grayscale:
        image = img.grayscale(image);
        break;
      case ImageFilterType.autoEnhance:
        // Use fast auto enhancement
        final tempPath = await FastEnhancer.process(inputPath, mode: FastEnhancer.auto);
        final tempFile = File(tempPath);
        if (await tempFile.exists()) {
          final enhancedBytes = await tempFile.readAsBytes();
          image = img.decodeImage(enhancedBytes) ?? image;
          await tempFile.delete();
        }
        break;
      case ImageFilterType.sharpDocument:
        // Use fast B&W enhancement
        final tempPath = await FastEnhancer.process(inputPath, mode: FastEnhancer.bw);
        final tempFile = File(tempPath);
        if (await tempFile.exists()) {
          final enhancedBytes = await tempFile.readAsBytes();
          image = img.decodeImage(enhancedBytes) ?? image;
          await tempFile.delete();
        }
        break;
    }

    // Apply brightness and contrast
    if (brightness != 0) {
      image = img.adjustColor(image, brightness: brightness);
    }
    if (contrast != 1) {
      image = img.adjustColor(image, contrast: contrast);
    }

    // Save filtered image
    final tempPath = await getTempPath();
    final fileName = '${AppConfig.tempPrefix}${_uuid.v4()}.jpg';
    final outputPath = p.join(tempPath, fileName);
    await File(outputPath).writeAsBytes(img.encodeJpg(image, quality: 95));

    return outputPath;
  }

  /// Rotate an image.
  static Future<String> rotateImage(String inputPath, int degrees) async {
    final file = File(inputPath);
    if (!await file.exists()) return inputPath;

    final bytes = await file.readAsBytes();
    var image = img.decodeImage(bytes);
    if (image == null) return inputPath;

    image = img.copyRotate(image, angle: degrees);

    final tempPath = await getTempPath();
    final fileName = '${AppConfig.tempPrefix}${_uuid.v4()}.jpg';
    final outputPath = p.join(tempPath, fileName);
    await File(outputPath).writeAsBytes(img.encodeJpg(image, quality: 95));

    return outputPath;
  }

  /// Generate a thumbnail from an image.
  static Future<String> generateThumbnail(String inputPath) async {
    return compressImage(
      inputPath,
      quality: 70,
      maxWidth: 300,
      maxHeight: 400,
    );
  }
}

/// Supported image filter types.
enum ImageFilterType {
  original,
  color,
  magicColor,
  blackAndWhite,
  grayscale,
  autoEnhance,
  sharpDocument,
}

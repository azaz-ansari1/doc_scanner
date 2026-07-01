import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:intl/intl.dart';
import '../../../core/config/app_config.dart';

/// Service for generating PDF documents from images.
class PdfService {
  /// Generate a PDF from a list of image file paths.
  static Future<String> generatePdf({
    required List<String> imagePaths,
    required String title,
    PdfPageFormat pageFormat = PdfPageFormat.a4,
    int compressionQuality = 85,
  }) async {
    final pdf = pw.Document();

    for (final imagePath in imagePaths) {
      final file = File(imagePath);
      if (await file.exists()) {
        final imageBytes = await file.readAsBytes();
        final image = pw.MemoryImage(imageBytes);

        pdf.addPage(
          pw.Page(
            pageFormat: pageFormat,
            build: (pw.Context context) {
              return pw.Center(
                child: pw.Image(
                  image,
                  fit: pw.BoxFit.contain,
                ),
              );
            },
          ),
        );
      }
    }

    // Save PDF to app documents directory
    final directory = await getApplicationDocumentsDirectory();
    final fileName = _generateFileName(title);
    final filePath = p.join(directory.path, AppConfig.documentsBox, fileName);

    // Ensure directory exists
    final dir = Directory(p.dirname(filePath));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());

    return filePath;
  }

  /// Generate a thumbnail PDF page (single page).
  static Future<String> generateThumbnailPdf({
    required String imagePath,
    required String title,
  }) async {
    return generatePdf(
      imagePaths: [imagePath],
      title: title,
    );
  }

  /// Generate default file name: DOC_YYYYMMDD_HHMMSS.pdf
  static String _generateFileName(String title) {
    final timestamp = DateFormat(AppConfig.fileNameDateFormat).format(DateTime.now());
    final sanitizedTitle = title.replaceAll(RegExp(r'[^\w\s-]'), '').trim();
    if (sanitizedTitle.isNotEmpty) {
      return '${sanitizedTitle}_$timestamp.pdf';
    }
    return '${AppConfig.pdfPrefix}$timestamp.pdf';
  }

  /// Get the documents directory path.
  static Future<String> getDocumentsPath() async {
    final directory = await getApplicationDocumentsDirectory();
    final docsPath = p.join(directory.path, AppConfig.documentsBox);
    final dir = Directory(docsPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return docsPath;
  }

  /// Get the thumbnails directory path.
  static Future<String> getThumbnailsPath() async {
    final directory = await getApplicationDocumentsDirectory();
    final thumbPath = p.join(directory.path, 'thumbnails');
    final dir = Directory(thumbPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return thumbPath;
  }

  /// Get file size in bytes.
  static Future<int> getFileSize(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      return await file.length();
    }
    return 0;
  }
}

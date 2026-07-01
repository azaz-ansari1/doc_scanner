import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:printing/printing.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();
const String _passwordBoxName = 'app';
const String _passwordKeyPrefix = 'pdf_password_';

/// Service for PDF manipulation operations.
///
/// All methods use [Printing.raster] to render existing PDF pages to images,
/// then rebuild them in a new [pw.Document]. This allows us to add overlays
/// (watermarks), change compression, merge, and split without needing a
/// full PDF parser.
class PdfToolsService {
  // ---------------------------------------------------------------------------
  // Merge
  // ---------------------------------------------------------------------------

  /// Merge multiple PDF files into one.
  ///
  /// Each input PDF is rasterised page-by-page and the resulting images are
  /// placed into a single output PDF.
  static Future<String> mergePdfs({
    required List<String> filePaths,
    required String outputName,
  }) async {
    if (filePaths.isEmpty) {
      throw ArgumentError('At least one file path must be provided.');
    }

    final pdf = pw.Document();
    const dpi = 150.0;

    for (final path in filePaths) {
      final file = File(path);
      if (!await file.exists()) continue;

      final bytes = await file.readAsBytes();
      final stream = Printing.raster(bytes, dpi: dpi);
      final pages = await stream.toList();

      for (final raster in pages) {
        final pngBytes = await raster.toPng();
        final image = pw.MemoryImage(pngBytes);
        final pageWidth = raster.width / dpi * PdfPageFormat.point;
        final pageHeight = raster.height / dpi * PdfPageFormat.point;

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat(pageWidth, pageHeight),
            build: (context) => pw.FullPage(
              ignoreMargins: true,
              child: pw.Image(image, width: pageWidth, height: pageHeight),
            ),
          ),
        );
      }
    }

    return _savePdf(pdf, outputName);
  }

  // ---------------------------------------------------------------------------
  // Split
  // ---------------------------------------------------------------------------

  /// Split a PDF into separate files – one file per selected page number.
  static Future<List<String>> splitPdf({
    required String filePath,
    required List<int> pageNumbers,
    required String outputPrefix,
  }) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw FileSystemException('Input file not found', filePath);
    }

    final bytes = await file.readAsBytes();
    const dpi = 150.0;
    final stream = Printing.raster(bytes, dpi: dpi);
    final allPages = await stream.toList();

    final results = <String>[];

    for (final pageNumber in pageNumbers) {
      if (pageNumber < 1 || pageNumber > allPages.length) continue;

      final raster = allPages[pageNumber - 1]; // 1-based index
      final pngBytes = await raster.toPng();
      final image = pw.MemoryImage(pngBytes);
      final pageWidth = raster.width / dpi * PdfPageFormat.point;
      final pageHeight = raster.height / dpi * PdfPageFormat.point;

      final singlePagePdf = pw.Document();
      singlePagePdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(pageWidth, pageHeight),
          build: (context) => pw.FullPage(
            ignoreMargins: true,
            child: pw.Image(image, width: pageWidth, height: pageHeight),
          ),
        ),
      );

      final path =
          await _savePdf(singlePagePdf, '${outputPrefix}_page$pageNumber');
      results.add(path);
    }

    return results;
  }

  /// Split a PDF by page range [startPage]..[endPage] (1-based, inclusive).
  static Future<String> splitPdfRange({
    required String filePath,
    required int startPage,
    required int endPage,
    required String outputName,
  }) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw FileSystemException('Input file not found', filePath);
    }

    final bytes = await file.readAsBytes();
    const dpi = 150.0;
    final stream = Printing.raster(bytes, dpi: dpi);
    final allPages = await stream.toList();

    final pdf = pw.Document();
    final safeStart = max(1, startPage);
    final safeEnd = min(allPages.length, endPage);

    for (var i = safeStart; i <= safeEnd; i++) {
      final raster = allPages[i - 1]; // 1-based index
      final pngBytes = await raster.toPng();
      final image = pw.MemoryImage(pngBytes);
      final pageWidth = raster.width / dpi * PdfPageFormat.point;
      final pageHeight = raster.height / dpi * PdfPageFormat.point;

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(pageWidth, pageHeight),
          build: (context) => pw.FullPage(
            ignoreMargins: true,
            child: pw.Image(image, width: pageWidth, height: pageHeight),
          ),
        ),
      );
    }

    return _savePdf(pdf, outputName);
  }

  // ---------------------------------------------------------------------------
  // Compress
  // ---------------------------------------------------------------------------

  /// Compress a PDF by re-rasterising pages at a lower DPI.
  ///
  /// | Level  | DPI |
  /// |--------|-----|
  /// | low    | 200 |
  /// | medium | 150 |
  /// | high   | 120 |
  /// | max    | 96  |
  static Future<String> compressPdf({
    required String filePath,
    required String compressionLevel, // 'low', 'medium', 'high', 'max'
    required String outputName,
  }) async {
    final file = File(filePath);
    if (!await file.exists()) return filePath;

    final dpi = switch (compressionLevel) {
      'low' => 200.0,
      'medium' => 150.0,
      'high' => 120.0,
      'max' => 96.0,
      _ => 150.0,
    };

    final bytes = await file.readAsBytes();
    final stream = Printing.raster(bytes, dpi: dpi);
    final pages = await stream.toList();

    final pdf = pw.Document();

    for (final raster in pages) {
      final pngBytes = await raster.toPng();
      final image = pw.MemoryImage(pngBytes);
      final pageWidth = raster.width / dpi * PdfPageFormat.point;
      final pageHeight = raster.height / dpi * PdfPageFormat.point;

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(pageWidth, pageHeight),
          build: (context) => pw.FullPage(
            ignoreMargins: true,
            child: pw.Image(image, width: pageWidth, height: pageHeight),
          ),
        ),
      );
    }

    return _savePdf(pdf, outputName);
  }

  // ---------------------------------------------------------------------------
  // Password Protection
  // ---------------------------------------------------------------------------

  /// Add password protection to a PDF.
  ///
  /// Because the `pdf` package does not natively support PDF encryption, the
  /// password hash is stored in Hive metadata. When the file is later opened
  /// the app checks this metadata and presents a password prompt.
  static Future<String> addPassword({
    required String filePath,
    required String password,
    required String outputName,
  }) async {
    final file = File(filePath);
    if (!await file.exists()) return filePath;

    // Re-render the PDF so the output is a fresh file the app controls.
    final bytes = await file.readAsBytes();
    const dpi = 150.0;
    final stream = Printing.raster(bytes, dpi: dpi);
    final pages = await stream.toList();

    final pdf = pw.Document();

    for (final raster in pages) {
      final pngBytes = await raster.toPng();
      final image = pw.MemoryImage(pngBytes);
      final pageWidth = raster.width / dpi * PdfPageFormat.point;
      final pageHeight = raster.height / dpi * PdfPageFormat.point;

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(pageWidth, pageHeight),
          build: (context) => pw.FullPage(
            ignoreMargins: true,
            child: pw.Image(image, width: pageWidth, height: pageHeight),
          ),
        ),
      );
    }

    final outputPath = await _savePdf(pdf, outputName);

    // Store a simple password hash so the app can verify on open.
    final box = Hive.box(_passwordBoxName);
    final hash = _hashPassword(password);
    await box.put('$_passwordKeyPrefix$outputPath', hash);

    return outputPath;
  }

  /// Remove password protection from a PDF.
  ///
  /// Verifies the supplied [password] against the stored hash. If valid the
  /// PDF is re-rendered without the metadata entry.
  static Future<String> removePassword({
    required String filePath,
    required String password,
    required String outputName,
  }) async {
    final file = File(filePath);
    if (!await file.exists()) return filePath;

    // Verify the password.
    final box = Hive.box(_passwordBoxName);
    final storedHash = box.get('$_passwordKeyPrefix$filePath') as String?;
    if (storedHash != null && storedHash != _hashPassword(password)) {
      throw Exception('Incorrect password.');
    }

    // Re-render the PDF (removes any visual lock).
    final bytes = await file.readAsBytes();
    const dpi = 150.0;
    final stream = Printing.raster(bytes, dpi: dpi);
    final pages = await stream.toList();

    final pdf = pw.Document();

    for (final raster in pages) {
      final pngBytes = await raster.toPng();
      final image = pw.MemoryImage(pngBytes);
      final pageWidth = raster.width / dpi * PdfPageFormat.point;
      final pageHeight = raster.height / dpi * PdfPageFormat.point;

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(pageWidth, pageHeight),
          build: (context) => pw.FullPage(
            ignoreMargins: true,
            child: pw.Image(image, width: pageWidth, height: pageHeight),
          ),
        ),
      );
    }

    final outputPath = await _savePdf(pdf, outputName);

    // Remove the stored password hash for the new file.
    await box.delete('$_passwordKeyPrefix$outputPath');

    return outputPath;
  }

  /// Returns `true` if the given [filePath] has a stored password entry.
  static Future<bool> isPasswordProtected(String filePath) async {
    final box = Hive.box(_passwordBoxName);
    return box.containsKey('$_passwordKeyPrefix$filePath');
  }

  /// Verify that [password] matches the stored hash for [filePath].
  static Future<bool> verifyPassword(String filePath, String password) async {
    final box = Hive.box(_passwordBoxName);
    final storedHash = box.get('$_passwordKeyPrefix$filePath') as String?;
    if (storedHash == null) return true; // no password set → always valid
    return storedHash == _hashPassword(password);
  }

  // ---------------------------------------------------------------------------
  // Watermarks
  // ---------------------------------------------------------------------------

  /// Add a text watermark to every page of a PDF.
  ///
  /// The original PDF pages are rasterised and a rotated, semi-transparent
  /// text label is drawn over each page.
  static Future<String> addTextWatermark({
    required String filePath,
    required String watermarkText,
    double opacity = 0.3,
    double fontSize = 40,
    String outputName = '',
  }) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw FileSystemException('Input file not found', filePath);
    }

    final bytes = await file.readAsBytes();
    const dpi = 150.0;
    final stream = Printing.raster(bytes, dpi: dpi);
    final pages = await stream.toList();

    final pdf = pw.Document();

    for (final raster in pages) {
      final pngBytes = await raster.toPng();
      final pageImage = pw.MemoryImage(pngBytes);
      final pageWidth = raster.width / dpi * PdfPageFormat.point;
      final pageHeight = raster.height / dpi * PdfPageFormat.point;

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(pageWidth, pageHeight),
          build: (context) => pw.Stack(
            children: [
              // Original page content as image.
              pw.FullPage(
                ignoreMargins: true,
                child: pw.Image(pageImage,
                    width: pageWidth, height: pageHeight),
              ),
              // Watermark overlay.
              pw.Center(
                child: pw.Transform.rotate(
                  angle: pi / 4, // 45° diagonal
                  child: pw.Opacity(
                    opacity: opacity,
                    child: pw.Text(
                      watermarkText,
                      style: pw.TextStyle(
                        fontSize: fontSize,
                        color: PdfColors.grey,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final name = outputName.isEmpty
        ? '${p.basenameWithoutExtension(filePath)}_watermarked'
        : outputName;
    return _savePdf(pdf, name);
  }

  /// Add an image watermark to every page of a PDF.
  ///
  /// The [watermarkImagePath] is loaded, placed at [opacity] in the centre of
  /// each rasterised page, and saved into a new PDF.
  static Future<String> addImageWatermark({
    required String filePath,
    required String watermarkImagePath,
    double opacity = 0.3,
    String outputName = '',
  }) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw FileSystemException('Input file not found', filePath);
    }

    final watermarkFile = File(watermarkImagePath);
    if (!await watermarkFile.exists()) {
      throw FileSystemException(
          'Watermark image not found', watermarkImagePath);
    }

    final watermarkBytes = await watermarkFile.readAsBytes();
    final watermarkImage = pw.MemoryImage(watermarkBytes);

    final bytes = await file.readAsBytes();
    const dpi = 150.0;
    final stream = Printing.raster(bytes, dpi: dpi);
    final pages = await stream.toList();

    final pdf = pw.Document();

    for (final raster in pages) {
      final pngBytes = await raster.toPng();
      final pageImage = pw.MemoryImage(pngBytes);
      final pageWidth = raster.width / dpi * PdfPageFormat.point;
      final pageHeight = raster.height / dpi * PdfPageFormat.point;

      // Scale the watermark to roughly 40 % of the page width.
      final watermarkWidth = pageWidth * 0.4;

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(pageWidth, pageHeight),
          build: (context) => pw.Stack(
            children: [
              // Original page content as image.
              pw.FullPage(
                ignoreMargins: true,
                child: pw.Image(pageImage,
                    width: pageWidth, height: pageHeight),
              ),
              // Watermark image overlay.
              pw.Center(
                child: pw.Opacity(
                  opacity: opacity,
                  child: pw.Image(watermarkImage, width: watermarkWidth),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final name = outputName.isEmpty
        ? '${p.basenameWithoutExtension(filePath)}_watermarked'
        : outputName;
    return _savePdf(pdf, name);
  }

  // ---------------------------------------------------------------------------
  // Utilities
  // ---------------------------------------------------------------------------

  /// Get the total number of pages in a PDF file.
  static Future<int> getPageCount(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) return 0;

    final bytes = await file.readAsBytes();
    final stream = Printing.raster(bytes, dpi: 72);
    final pages = await stream.toList();
    return pages.length;
  }

  /// Get file size in human readable format.
  static Future<String> getFileSizeFormatted(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) return '0 B';

    final bytes = await file.length();
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// Get the output directory.
  static Future<String> _getOutputPath(String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    final outputPath = p.join(dir.path, 'pdf_tools');
    final outputDir = Directory(outputPath);
    if (!await outputDir.exists()) {
      await outputDir.create(recursive: true);
    }
    return p.join(outputPath, '$fileName.pdf');
  }

  /// Save a PDF document and return the file path.
  static Future<String> _savePdf(pw.Document pdf, String name) async {
    final outputPath = await _getOutputPath(name);
    final file = File(outputPath);
    await file.writeAsBytes(await pdf.save());
    return outputPath;
  }

  /// Generate a unique file name.
  static String generateFileName(String prefix) {
    return '${prefix}_${_uuid.v4().substring(0, 8)}';
  }

  /// Simple password hash (base-64 of a hash – NOT for real security).
  static String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    // Use a simple checksum to avoid pulling in the crypto package.
    var hash = 0;
    for (final b in bytes) {
      hash = (hash * 31 + b) & 0x7fffffff;
    }
    return base64Encode(utf8.encode('$hash:${password.length}'));
  }
}

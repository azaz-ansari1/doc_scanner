import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:path_provider/path_provider.dart';

/// Service to render annotations onto PDF files and save the result.
class PdfAnnotationService {
  /// Save annotations to a new PDF with annotations rendered on each page.
  /// Returns the path of the annotated PDF.
  static Future<String> saveAnnotatedPdf({
    required String originalPdfPath,
    required List<Map<String, dynamic>> annotations,
  }) async {
    try {
      final file = File(originalPdfPath);
      if (!await file.exists()) return originalPdfPath;

      final originalBytes = await file.readAsBytes();

      // Get page count by rasterizing
      final pages = await Printing.raster(originalBytes, dpi: 72, pages: [0]).toList();
      final pageCount = pages.isNotEmpty ? await _getPageCount(originalBytes) : 1;

      // Build a new PDF with annotations
      final pdf = pw.Document();

      for (int pageNum = 0; pageNum < pageCount; pageNum++) {
        // Rasterize this page
        final rasterPages = await Printing.raster(
          originalBytes,
          dpi: 150,
          pages: [pageNum],
        ).toList();

        if (rasterPages.isEmpty) continue;

        final pageImage = await rasterPages[0].toPng();
        final memoryImage = pw.MemoryImage(pageImage);

        // Get page dimensions from raster info
        final pageWidth = rasterPages[0].width.toDouble();
        final pageHeight = rasterPages[0].height.toDouble();

        // Filter annotations for this page
        final pageAnnotations = annotations.where((a) {
          final pageIndex = a['page'] as int? ?? 0;
          return pageIndex == pageNum;
        }).toList();

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat(pageWidth, pageHeight),
            build: (pw.Context context) {
              return pw.Stack(
                children: [
                  // Background: original page as image
                  pw.Positioned.fill(
                    child: pw.Image(memoryImage, fit: pw.BoxFit.fill),
                  ),

                  // Annotations overlay
                  ...pageAnnotations.map((a) => _buildAnnotation(a, pageWidth, pageHeight)),
                ],
              );
            },
          ),
        );
      }

      // Save the annotated PDF
      final annotatedBytes = await pdf.save();
      final tempDir = await getTemporaryDirectory();
      final outputPath = p.join(tempDir.path, 'ANNOTATED_${const Uuid().v4()}.pdf');
      await File(outputPath).writeAsBytes(annotatedBytes);

      return outputPath;
    } catch (e) {
      return originalPdfPath;
    }
  }

  /// Get page count from PDF bytes by rasterizing first page and checking.
  static Future<int> _getPageCount(Uint8List pdfBytes) async {
    try {
      // Try to raster a large range to find page count
      // This is a workaround since we can't directly open the PDF for reading
      final pages = await Printing.raster(pdfBytes, dpi: 72).toList();
      return pages.length;
    } catch (e) {
      return 1;
    }
  }

  /// Build a single annotation widget for the PDF.
  static pw.Widget _buildAnnotation(
    Map<String, dynamic> annotation,
    double pageWidth,
    double pageHeight,
  ) {
    final tool = annotation['tool'] as int? ?? 0;
    final x = (annotation['x'] as double? ?? 0.5) * pageWidth;
    final y = (annotation['y'] as double? ?? 0.5) * pageHeight;
    final colorValue = annotation['color'] as int? ?? 0xFF000000;
    final text = annotation['text'] as String? ?? '';
    final pdfColor = PdfColor.fromInt(colorValue);

    switch (tool) {
      case 0: // Highlight
        return pw.Positioned(
          left: max(0, x - 30),
          top: max(0, y - 8),
          child: pw.Container(
            width: 60,
            height: 16,
            color: PdfColor.fromInt(colorValue & 0x00FFFFFF | 0x59000000), // 35% alpha
          ),
        );

      case 1: // Underline
        return pw.Positioned(
          left: max(0, x - 30),
          top: y + 6,
          child: pw.Container(width: 60, height: 2, color: pdfColor),
        );

      case 2: // Freehand (render as a visible mark)
        return pw.Positioned(
          left: max(0, x - 4),
          top: max(0, y - 4),
          child: pw.Container(
            width: 8,
            height: 8,
            decoration: pw.BoxDecoration(color: pdfColor, shape: pw.BoxShape.circle),
          ),
        );

      case 3: // Text
        return pw.Positioned(
          left: max(0, x),
          top: max(0, y),
          child: pw.Text(
            text.isEmpty ? 'Text' : text,
            style: pw.TextStyle(color: pdfColor, fontSize: 14),
          ),
        );

      case 4: // Note
        return pw.Positioned(
          left: max(0, x),
          top: max(0, y),
          child: pw.Container(
            padding: const pw.EdgeInsets.all(6),
            constraints: const pw.BoxConstraints(maxWidth: 150),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromInt(0x4DFFEB3B), // yellow 30% alpha
              border: pw.Border.all(color: PdfColors.amber, width: 1),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Text(
              text.isEmpty ? 'Note' : text,
              style: const pw.TextStyle(color: PdfColors.black, fontSize: 10),
            ),
          ),
        );

      case 5: // Signature
        return pw.Positioned(
          left: max(0, x - 40),
          top: max(0, y - 12),
          child: pw.Container(
            width: 80,
            height: 24,
            decoration: pw.BoxDecoration(border: pw.Border.all(color: pdfColor)),
            child: pw.Center(
              child: pw.Text(
                text.isEmpty ? 'Sign' : text,
                style: pw.TextStyle(color: pdfColor, fontSize: 10),
              ),
            ),
          ),
        );

      default:
        return pw.SizedBox.shrink();
    }
  }
}

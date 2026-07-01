import 'dart:io';
import 'dart:math';
import 'package:image/image.dart' as img;
import 'package:uuid/uuid.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

/// Image statistics for analysis.
class _ImageStats {
  final int brightness;
  final int contrast;
  final bool isGrayscale;

  _ImageStats({
    required this.brightness,
    required this.contrast,
    required this.isGrayscale,
  });
}

/// Complete document enhancement pipeline.
/// Transforms raw photos into professional, digital-looking scans.
class DocumentEnhancerService {
  /// Enhancement modes for different document types.
  static const String auto = 'auto';
  static const String original = 'original';
  static const String bwDocument = 'bw_document';
  static const String colorDocument = 'color_document';
  static const String sharpen = 'sharpen';
  static const String highContrast = 'high_contrast';

  /// Process document with selected enhancement mode.
  static Future<String> processDocument(
    String imagePath, {
    String mode = auto,
    List<List<double>>? corners,
  }) async {
    final bytes = await File(imagePath).readAsBytes();
    var image = img.decodeImage(bytes);
    if (image == null) return imagePath;

    // Step 1: Apply perspective correction if corners provided
    if (corners != null && corners.length == 4) {
      image = _applyPerspective(image, corners);
    }

    // Step 2: Apply enhancement based on mode
    switch (mode) {
      case original:
        // No enhancement
        break;
      case bwDocument:
        image = _applyBwDocument(image);
        break;
      case colorDocument:
        image = _applyColorDocument(image);
        break;
      case sharpen:
        image = _applySharpen(image);
        break;
      case highContrast:
        image = _applyHighContrast(image);
        break;
      case auto:
      default:
        image = _applyAutoEnhance(image);
        break;
    }

    // Step 3: Save to temp file
    return _saveImage(image);
  }

  /// Auto enhancement — ML decides best processing.
  static img.Image _applyAutoEnhance(img.Image image) {
    // Analyze image characteristics
    final stats = _analyzeImage(image);

    // Decide processing based on analysis
    if (stats.isGrayscale || stats.contrast < 30) {
      // Low contrast or grayscale → enhance and sharpen
      return _applyColorDocument(_applySharpen(image));
    } else if (stats.brightness < 80) {
      // Dark image → brighten and enhance
      return _applyColorDocument(_brighten(image));
    } else if (stats.contrast > 100) {
      // High contrast → just sharpen
      return _applySharpen(image);
    } else {
      // Normal → full enhancement
      return _applyColorDocument(image);
    }
  }

  /// B&W document mode — clean text documents.
  static img.Image _applyBwDocument(img.Image image) {
    // Convert to grayscale
    var gray = _toGrayscale(image);

    // Apply shadow removal
    gray = _removeShadows(gray);

    // Apply CLAHE-like enhancement
    gray = _enhanceContrast(gray);

    // Apply Sauvola binarization
    gray = _binarizeSauvola(gray);

    // Clean up noise
    gray = _morphologicalClean(gray);

    return gray;
  }

  /// Color document mode — preserve colors while enhancing.
  static img.Image _applyColorDocument(img.Image image) {
    // Remove shadows while preserving colors
    var result = _removeShadowsColor(image);

    // Enhance contrast
    result = _enhanceContrastColor(result);

    // Sharpen
    result = _unsharpMask(result);

    return result;
  }

  /// Sharpen mode — for blurry captures.
  static img.Image _applySharpen(img.Image image) {
    return _unsharpMask(image, amount: 2.0);
  }

  /// High contrast mode — for faded documents.
  static img.Image _applyHighContrast(img.Image image) {
    var result = _toGrayscale(image);
    result = _enhanceContrast(result, clipLimit: 3.0);
    result = _applyAdaptiveThreshold(result);
    return result;
  }

  // ─── Image Analysis ───

  static _ImageStats _analyzeImage(img.Image image) {
    int totalBrightness = 0;
    int minBrightness = 255;
    int maxBrightness = 0;
    int grayscaleCount = 0;

    for (int y = 0; y < image.height; y += 10) {
      for (int x = 0; x < image.width; x += 10) {
        final pixel = image.getPixel(x, y);
        final brightness = (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b).toInt();

        totalBrightness += brightness;
        if (brightness < minBrightness) minBrightness = brightness;
        if (brightness > maxBrightness) maxBrightness = brightness;

        // Check if grayscale
        final diff = (pixel.r - pixel.g).abs() + (pixel.g - pixel.b).abs();
        if (diff < 10) grayscaleCount++;
      }
    }

    final samples = (image.width ~/ 10) * (image.height ~/ 10);

    return _ImageStats(
      brightness: totalBrightness ~/ max(1, samples),
      contrast: maxBrightness - minBrightness,
      isGrayscale: grayscaleCount > samples * 0.8,
    );
  }

  // ─── Perspective Transform ───

  static img.Image _applyPerspective(img.Image image, List<List<double>> corners) {
    // Calculate output dimensions
    final widthTop = _distance(corners[0], corners[1]);
    final widthBottom = _distance(corners[3], corners[2]);
    final heightLeft = _distance(corners[0], corners[3]);
    final heightRight = _distance(corners[1], corners[2]);

    final outWidth = max(widthTop, widthBottom).toInt();
    final outHeight = max(heightLeft, heightRight).toInt();

    final output = img.Image(width: outWidth, height: outHeight);

    // Compute homography
    final h = _computeHomography(corners, outWidth, outHeight);
    if (h == null) return image;

    final hInv = _invertMatrix(h);
    if (hInv == null) return image;

    // Apply warp
    for (int y = 0; y < outHeight; y++) {
      for (int x = 0; x < outWidth; x++) {
        final src = _transformPoint(hInv, x.toDouble(), y.toDouble());
        if (src != null && src[0] >= 0 && src[0] < image.width - 1 &&
            src[1] >= 0 && src[1] < image.height - 1) {
          final pixel = _bilinearInterpolate(image, src[0], src[1]);
          output.setPixelRgba(x, y, pixel[0], pixel[1], pixel[2], 255);
        }
      }
    }

    return output;
  }

  // ─── Shadow Removal ───

  static img.Image _removeShadows(img.Image image) {
    final background = _morphologicalClosing(image, kernelSize: 21);
    final result = img.Image(width: image.width, height: image.height);

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final bg = background.getPixel(x, y);
        final corrected = (pixel.r.toInt() - bg.r.toInt() + 128).clamp(0, 255);
        result.setPixelRgba(x, y, corrected, corrected, corrected, 255);
      }
    }

    return result;
  }

  static img.Image _removeShadowsColor(img.Image image) {
    // Convert to grayscale for background estimation
    final gray = _toGrayscale(image);
    final background = _morphologicalClosing(gray, kernelSize: 21);

    // Apply correction to each channel
    final result = img.Image(width: image.width, height: image.height);
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final bg = background.getPixel(x, y);

        final r = (pixel.r - bg.r + 128).clamp(0, 255).toInt();
        final g = (pixel.g - bg.g + 128).clamp(0, 255).toInt();
        final b = (pixel.b - bg.b + 128).clamp(0, 255).toInt();

        result.setPixelRgba(x, y, r, g, b, 255);
      }
    }

    return result;
  }

  // ─── Contrast Enhancement ───

  static img.Image _enhanceContrast(img.Image image, {double clipLimit = 2.0}) {
    // Histogram equalization with CLAHE-like local adaptation
    final histogram = List<int>.filled(256, 0);
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final gray = pixel.r.toInt().clamp(0, 255);
        histogram[gray]++;
      }
    }

    final totalPixels = image.width * image.height;
    final cdf = List<double>.filled(256, 0);
    cdf[0] = histogram[0] / totalPixels;
    for (int i = 1; i < 256; i++) {
      cdf[i] = cdf[i - 1] + histogram[i] / totalPixels;
    }

    final result = img.Image(width: image.width, height: image.height);
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final gray = pixel.r.toInt().clamp(0, 255);
        final equalized = (cdf[gray] * 255).toInt();

        // Blend 70% equalized
        final newGray = (gray * 0.3 + equalized * 0.7).toInt();
        result.setPixelRgba(x, y, newGray, newGray, newGray, 255);
      }
    }

    return result;
  }

  static img.Image _enhanceContrastColor(img.Image image) {
    // Apply CLAHE to each channel separately
    final result = img.Image(width: image.width, height: image.height);

    for (int channel = 0; channel < 3; channel++) {
      final histogram = List<int>.filled(256, 0);

      for (int y = 0; y < image.height; y++) {
        for (int x = 0; x < image.width; x++) {
          final pixel = image.getPixel(x, y);
          final val = channel == 0 ? pixel.r : (channel == 1 ? pixel.g : pixel.b);
          histogram[val.toInt().clamp(0, 255)]++;
        }
      }

      final totalPixels = image.width * image.height;
      final cdf = List<double>.filled(256, 0);
      cdf[0] = histogram[0] / totalPixels;
      for (int i = 1; i < 256; i++) {
        cdf[i] = cdf[i - 1] + histogram[i] / totalPixels;
      }

      for (int y = 0; y < image.height; y++) {
        for (int x = 0; x < image.width; x++) {
          final pixel = image.getPixel(x, y);
          final val = channel == 0 ? pixel.r : (channel == 1 ? pixel.g : pixel.b);
          final equalized = (cdf[val.toInt().clamp(0, 255)] * 255).toInt();
          final newGray = (val * 0.3 + equalized * 0.7).toInt();

          final r = channel == 0 ? newGray : pixel.r.toInt();
          final g = channel == 1 ? newGray : pixel.g.toInt();
          final b = channel == 2 ? newGray : pixel.b.toInt();
          result.setPixelRgba(x, y, r, g, b, 255);
        }
      }
    }

    return result;
  }

  // ─── Binarization ───

  static img.Image _binarizeSauvola(img.Image image) {
    final result = img.Image(width: image.width, height: image.height);
    final blockSize = 15;
    final k = 0.2;
    final R = 128;

    // Integral images
    final integral = List<List<double>>.generate(
      image.height + 1, (_) => List<double>.filled(image.width + 1, 0),
    );
    final integralSq = List<List<double>>.generate(
      image.height + 1, (_) => List<double>.filled(image.width + 1, 0),
    );

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final val = image.getPixel(x, y).r.toDouble();
        integral[y + 1][x + 1] = integral[y][x + 1] + integral[y + 1][x] - integral[y][x] + val;
        integralSq[y + 1][x + 1] = integralSq[y][x + 1] + integralSq[y + 1][x] - integralSq[y][x] + val * val;
      }
    }

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final half = blockSize ~/ 2;
        final y1 = max(0, y - half);
        final x1 = max(0, x - half);
        final y2 = min(image.height - 1, y + half);
        final x2 = min(image.width - 1, x + half);

        final area = (y2 - y1 + 1) * (x2 - x1 + 1);
        final sum = integral[y2 + 1][x2 + 1] - integral[y1][x2 + 1] - integral[y2 + 1][x1] + integral[y1][x1];
        final sumSq = integralSq[y2 + 1][x2 + 1] - integralSq[y1][x2 + 1] - integralSq[y2 + 1][x1] + integralSq[y1][x1];

        final mean = sum / area;
        final variance = sumSq / area - mean * mean;
        final stddev = sqrt(max(0, variance));
        final threshold = mean * (1 + k * (stddev / R - 1));

        final val = image.getPixel(x, y).r;
        final binary = val > threshold ? 255 : 0;
        result.setPixelRgba(x, y, binary, binary, binary, 255);
      }
    }

    return result;
  }

  static img.Image _applyAdaptiveThreshold(img.Image image) {
    return _binarizeSauvola(image);
  }

  // ─── Sharpening ───

  static img.Image _unsharpMask(img.Image image, {double amount = 1.5}) {
    // Create blurred version
    final blurred = _gaussianBlur(image, 3);

    // Subtract blurred from original
    final result = img.Image(width: image.width, height: image.height);
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final original = image.getPixel(x, y);
        final blur = blurred.getPixel(x, y);

        final r = (original.r + (original.r - blur.r) * amount).clamp(0, 255).toInt();
        final g = (original.g + (original.g - blur.g) * amount).clamp(0, 255).toInt();
        final b = (original.b + (original.b - blur.b) * amount).clamp(0, 255).toInt();

        result.setPixelRgba(x, y, r, g, b, 255);
      }
    }

    return result;
  }

  // ─── Morphological Operations ───

  static img.Image _morphologicalClosing(img.Image image, {required int kernelSize}) {
    final dilated = _dilate(image, kernelSize);
    return _erode(dilated, kernelSize);
  }

  static img.Image _morphologicalClean(img.Image image) {
    // Open = Erosion followed by Dilation
    final eroded = _erode(image, 3);
    return _dilate(eroded, 3);
  }

  static img.Image _dilate(img.Image image, int kernelSize) {
    final result = img.Image(width: image.width, height: image.height);
    final half = kernelSize ~/ 2;

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        double maxVal = 0;
        for (int ky = -half; ky <= half; ky++) {
          for (int kx = -half; kx <= half; kx++) {
            final ny = y + ky;
            final nx = x + kx;
            if (ny >= 0 && ny < image.height && nx >= 0 && nx < image.width) {
              final val = image.getPixel(nx, ny).r;
              if (val > maxVal) maxVal = val.toDouble();
            }
          }
        }
        result.setPixelRgba(x, y, maxVal.toInt(), maxVal.toInt(), maxVal.toInt(), 255);
      }
    }

    return result;
  }

  static img.Image _erode(img.Image image, int kernelSize) {
    final result = img.Image(width: image.width, height: image.height);
    final half = kernelSize ~/ 2;

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        double minVal = 255;
        for (int ky = -half; ky <= half; ky++) {
          for (int kx = -half; kx <= half; kx++) {
            final ny = y + ky;
            final nx = x + kx;
            if (ny >= 0 && ny < image.height && nx >= 0 && nx < image.width) {
              final val = image.getPixel(nx, ny).r;
              if (val < minVal) minVal = val.toDouble();
            }
          }
        }
        result.setPixelRgba(x, y, minVal.toInt(), minVal.toInt(), minVal.toInt(), 255);
      }
    }

    return result;
  }

  // ─── Gaussian Blur ───

  static img.Image _gaussianBlur(img.Image image, int radius) {
    final kernel = [
      [1, 2, 1],
      [2, 4, 2],
      [1, 2, 1],
    ];
    final divisor = 16;

    final result = img.Image(width: image.width, height: image.height);

    for (int y = 1; y < image.height - 1; y++) {
      for (int x = 1; x < image.width - 1; x++) {
        int r = 0, g = 0, b = 0;
        for (int ky = -1; ky <= 1; ky++) {
          for (int kx = -1; kx <= 1; kx++) {
            final pixel = image.getPixel(x + kx, y + ky);
            final weight = kernel[ky + 1][kx + 1];
            r += (pixel.r * weight).toInt();
            g += (pixel.g * weight).toInt();
            b += (pixel.b * weight).toInt();
          }
        }
        result.setPixelRgba(x, y, r ~/ divisor, g ~/ divisor, b ~/ divisor, 255);
      }
    }

    return result;
  }

  // ─── Helpers ───

  static img.Image _toGrayscale(img.Image image) {
    final result = img.Image(width: image.width, height: image.height);
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final gray = (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b).toInt();
        result.setPixelRgba(x, y, gray, gray, gray, 255);
      }
    }
    return result;
  }

  static img.Image _brighten(img.Image image) {
    final result = img.Image(width: image.width, height: image.height);
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final r = (pixel.r * 1.3).clamp(0, 255).toInt();
        final g = (pixel.g * 1.3).clamp(0, 255).toInt();
        final b = (pixel.b * 1.3).clamp(0, 255).toInt();
        result.setPixelRgba(x, y, r, g, b, 255);
      }
    }
    return result;
  }

  static Future<String> _saveImage(img.Image image) async {
    final dir = await getTemporaryDirectory();
    final fileName = 'SCAN_${const Uuid().v4()}.jpg';
    final path = p.join(dir.path, fileName);
    await File(path).writeAsBytes(img.encodeJpg(image, quality: 95));
    return path;
  }

  static List<double>? _transformPoint(List<List<double>> m, double x, double y) {
    final w = m[2][0] * x + m[2][1] * y + m[2][2];
    if (w.abs() < 1e-10) return null;
    return [
      (m[0][0] * x + m[0][1] * y + m[0][2]) / w,
      (m[1][0] * x + m[1][1] * y + m[1][2]) / w,
    ];
  }

  static List<int> _bilinearInterpolate(img.Image image, double x, double y) {
    final x0 = x.toInt();
    final y0 = y.toInt();
    final x1 = min(x0 + 1, image.width - 1);
    final y1 = min(y0 + 1, image.height - 1);

    final fx = x - x0;
    final fy = y - y0;

    final p00 = image.getPixel(x0, y0);
    final p10 = image.getPixel(x1, y0);
    final p01 = image.getPixel(x0, y1);
    final p11 = image.getPixel(x1, y1);

    final r = (p00.r * (1 - fx) * (1 - fy) + p10.r * fx * (1 - fy) +
            p01.r * (1 - fx) * fy + p11.r * fx * fy).clamp(0, 255).toInt();
    final g = (p00.g * (1 - fx) * (1 - fy) + p10.g * fx * (1 - fy) +
            p01.g * (1 - fx) * fy + p11.g * fx * fy).clamp(0, 255).toInt();
    final b = (p00.b * (1 - fx) * (1 - fy) + p10.b * fx * (1 - fy) +
            p01.b * (1 - fx) * fy + p11.b * fx * fy).clamp(0, 255).toInt();

    return [r, g, b];
  }

  static List<List<double>>? _computeHomography(List<List<double>> src, int outWidth, int outHeight) {
    final dst = [
      [0.0, 0.0],
      [outWidth - 1.0, 0.0],
      [outWidth - 1.0, outHeight - 1.0],
      [0.0, outHeight - 1.0],
    ];

    final a = List<List<double>>.generate(8, (_) => List<double>.filled(8, 0));
    final b = List<double>.filled(8, 0);

    for (int i = 0; i < 4; i++) {
      final sx = src[i][0], sy = src[i][1];
      final dx = dst[i][0], dy = dst[i][1];

      a[i * 2][0] = sx;
      a[i * 2][1] = sy;
      a[i * 2][2] = 1;
      a[i * 2][6] = -dx * sx;
      a[i * 2][7] = -dx * sy;
      b[i * 2] = dx;

      a[i * 2 + 1][3] = sx;
      a[i * 2 + 1][4] = sy;
      a[i * 2 + 1][5] = 1;
      a[i * 2 + 1][6] = -dy * sx;
      a[i * 2 + 1][7] = -dy * sy;
      b[i * 2 + 1] = dy;
    }

    final h = _solveLinearSystem(a, b);
    if (h == null) return null;

    return [
      [h[0], h[1], h[2]],
      [h[3], h[4], h[5]],
      [h[6], h[7], 1.0],
    ];
  }

  static List<double>? _solveLinearSystem(List<List<double>> a, List<double> b) {
    final n = b.length;
    final augmented = List<List<double>>.generate(n, (i) => [...a[i], b[i]]);

    for (int col = 0; col < n; col++) {
      int maxRow = col;
      for (int row = col + 1; row < n; row++) {
        if (augmented[row][col].abs() > augmented[maxRow][col].abs()) {
          maxRow = row;
        }
      }
      final temp = augmented[col];
      augmented[col] = augmented[maxRow];
      augmented[maxRow] = temp;

      if (augmented[col][col].abs() < 1e-10) return null;

      for (int row = col + 1; row < n; row++) {
        final factor = augmented[row][col] / augmented[col][col];
        for (int j = col; j <= n; j++) {
          augmented[row][j] -= factor * augmented[col][j];
        }
      }
    }

    final x = List<double>.filled(n, 0);
    for (int i = n - 1; i >= 0; i--) {
      x[i] = augmented[i][n];
      for (int j = i + 1; j < n; j++) {
        x[i] -= augmented[i][j] * x[j];
      }
      x[i] /= augmented[i][i];
    }

    return x;
  }

  static List<List<double>>? _invertMatrix(List<List<double>> m) {
    final n = m.length;
    final augmented = List<List<double>>.generate(
      n, (i) => [...m[i], ...List<double>.filled(n, 0)],
    );
    for (int i = 0; i < n; i++) {
      augmented[i][n + i] = 1;
    }

    for (int col = 0; col < n; col++) {
      int maxRow = col;
      for (int row = col + 1; row < n; row++) {
        if (augmented[row][col].abs() > augmented[maxRow][col].abs()) {
          maxRow = row;
        }
      }
      final temp = augmented[col];
      augmented[col] = augmented[maxRow];
      augmented[maxRow] = temp;

      if (augmented[col][col].abs() < 1e-10) return null;

      final pivot = augmented[col][col];
      for (int j = 0; j < 2 * n; j++) {
        augmented[col][j] /= pivot;
      }

      for (int row = 0; row < n; row++) {
        if (row == col) continue;
        final factor = augmented[row][col];
        for (int j = 0; j < 2 * n; j++) {
          augmented[row][j] -= factor * augmented[col][j];
        }
      }
    }

    return List.generate(n, (i) => augmented[i].sublist(n));
  }

  static double _distance(List<double> a, List<double> b) {
    return sqrt(pow(a[0] - b[0], 2) + pow(a[1] - b[1], 2));
  }
}

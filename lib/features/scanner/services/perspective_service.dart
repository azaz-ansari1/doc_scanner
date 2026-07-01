import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

/// Advanced perspective transformation service.
/// Applies 4-point homography to create flat, scan-like documents.
class PerspectiveService {
  /// Apply perspective transformation to extract document.
  /// [corners] = [[x1,y1], [x2,y2], [x3,y3], [x4,y4]]
  /// Order: [topLeft, topRight, bottomRight, bottomLeft]
  static Future<img.Image?> transformDocument(
    String imagePath,
    List<List<double>> corners,
  ) async {
    final bytes = await _readImageBytes(imagePath);
    if (bytes == null) return null;

    final image = img.decodeImage(bytes);
    if (image == null) return null;

    return transformImage(image, corners);
  }

  /// Transform an image using 4-point perspective correction.
  static img.Image transformImage(img.Image image, List<List<double>> corners) {
    // Calculate output dimensions based on corner positions
    final widthTop = _distance(corners[0], corners[1]);
    final widthBottom = _distance(corners[3], corners[2]);
    final heightLeft = _distance(corners[0], corners[3]);
    final heightRight = _distance(corners[1], corners[2]);

    final outWidth = max(widthTop, widthBottom).toInt();
    final outHeight = max(heightLeft, heightRight).toInt();

    // Create output image
    final output = img.Image(width: outWidth, height: outHeight);

    // Compute inverse homography matrix
    final h = _computeHomography(corners, outWidth, outHeight);
    if (h == null) return image;

    final hInv = _invertMatrix(h);
    if (hInv == null) return image;

    // Apply perspective warp with bilinear interpolation
    for (int y = 0; y < outHeight; y++) {
      for (int x = 0; x < outWidth; x++) {
        // Map output pixel to source
        final src = _transformPoint(hInv, x.toDouble(), y.toDouble());

        if (src != null && src[0] >= 0 && src[0] < image.width - 1 &&
            src[1] >= 0 && src[1] < image.height - 1) {
          // Bilinear interpolation
          final pixel = _bilinearInterpolate(image, src[0], src[1]);
          output.setPixelRgba(x, y, pixel[0], pixel[1], pixel[2], 255);
        }
      }
    }

    return output;
  }

  /// Apply perspective with additional enhancements.
  static Future<img.Image?> transformEnhanced(
    String imagePath,
    List<List<double>> corners, {
    bool removeShadows = true,
    bool enhanceContrast = true,
    bool binarize = false,
  }) async {
    var result = await transformDocument(imagePath, corners);
    if (result == null) return null;

    if (removeShadows) {
      result = ShadowRemover.removeShadows(result);
    }

    if (enhanceContrast) {
      result = _enhanceContrast(result);
    }

    if (binarize) {
      result = _binarize(result);
    }

    return result;
  }

  // ─── Homography Computation ───

  static List<List<double>>? _computeHomography(
    List<List<double>> src,
    int outWidth,
    int outHeight,
  ) {
    // Destination points (rectangle)
    final dst = [
      [0.0, 0.0],
      [outWidth - 1.0, 0.0],
      [outWidth - 1.0, outHeight - 1.0],
      [0.0, outHeight - 1.0],
    ];

    // Build the linear system Ah = b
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

    // Solve using Gaussian elimination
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
    final augmented = List<List<double>>.generate(
      n, (i) => [...a[i], b[i]],
    );

    // Forward elimination
    for (int col = 0; col < n; col++) {
      // Find pivot
      int maxRow = col;
      for (int row = col + 1; row < n; row++) {
        if (augmented[row][col].abs() > augmented[maxRow][col].abs()) {
          maxRow = row;
        }
      }

      // Swap rows
      final temp = augmented[col];
      augmented[col] = augmented[maxRow];
      augmented[maxRow] = temp;

      if (augmented[col][col].abs() < 1e-10) return null;

      // Eliminate below
      for (int row = col + 1; row < n; row++) {
        final factor = augmented[row][col] / augmented[col][col];
        for (int j = col; j <= n; j++) {
          augmented[row][j] -= factor * augmented[col][j];
        }
      }
    }

    // Back substitution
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

  static List<double>? _transformPoint(List<List<double>> m, double x, double y) {
    final w = m[2][0] * x + m[2][1] * y + m[2][2];
    if (w.abs() < 1e-10) return null;

    return [
      (m[0][0] * x + m[0][1] * y + m[0][2]) / w,
      (m[1][0] * x + m[1][1] * y + m[1][2]) / w,
    ];
  }

  // ─── Bilinear Interpolation ───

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
            p01.r * (1 - fx) * fy + p11.r * fx * fy)
        .clamp(0, 255).toInt();
    final g = (p00.g * (1 - fx) * (1 - fy) + p10.g * fx * (1 - fy) +
            p01.g * (1 - fx) * fy + p11.g * fx * fy)
        .clamp(0, 255).toInt();
    final b = (p00.b * (1 - fx) * (1 - fy) + p10.b * fx * (1 - fy) +
            p01.b * (1 - fx) * fy + p11.b * fx * fy)
        .clamp(0, 255).toInt();

    return [r, g, b];
  }

  // ─── Enhancement Helpers ───

  static img.Image _enhanceContrast(img.Image image) {
    // CLAHE-like enhancement
    final result = img.Image(width: image.width, height: image.height);

    // Compute histogram
    final histogram = List<int>.filled(256, 0);
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final gray = (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b).toInt();
        histogram[gray.clamp(0, 255)]++;
      }
    }

    // Compute CDF
    final totalPixels = image.width * image.height;
    final cdf = List<double>.filled(256, 0);
    cdf[0] = histogram[0] / totalPixels;
    for (int i = 1; i < 256; i++) {
      cdf[i] = cdf[i - 1] + histogram[i] / totalPixels;
    }

    // Apply histogram equalization
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final gray = (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b).toInt();
        final equalized = (cdf[gray.clamp(0, 255)] * 255).toInt();

        // Blend original and equalized
        final blend = 0.7; // 70% equalized
        final newGray = (gray * (1 - blend) + equalized * blend).toInt();

        result.setPixelRgba(x, y, newGray, newGray, newGray, 255);
      }
    }

    return result;
  }

  static img.Image _binarize(img.Image image) {
    final result = img.Image(width: image.width, height: image.height);

    // Sauvola's binarization
    final blockSize = 15;
    final k = 0.2;
    final R = 128;

    // Compute integral image for fast local mean/stddev
    final integral = List<List<double>>.generate(
      image.height + 1, (_) => List<double>.filled(image.width + 1, 0),
    );
    final integralSq = List<List<double>>.generate(
      image.height + 1, (_) => List<double>.filled(image.width + 1, 0),
    );

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final gray = (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b);
        integral[y + 1][x + 1] = integral[y][x + 1] + integral[y + 1][x] - integral[y][x] + gray;
        integralSq[y + 1][x + 1] = integralSq[y][x + 1] + integralSq[y + 1][x] - integralSq[y][x] + gray * gray;
      }
    }

    // Apply Sauvola threshold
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

        final pixel = image.getPixel(x, y);
        final gray = (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b);
        final binary = gray > threshold ? 255 : 0;

        result.setPixelRgba(x, y, binary, binary, binary, 255);
      }
    }

    return result;
  }

  static double _distance(List<double> a, List<double> b) {
    return sqrt(pow(a[0] - b[0], 2) + pow(a[1] - b[1], 2));
  }

  static Future<Uint8List?> _readImageBytes(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) return null;
      return await file.readAsBytes();
    } catch (e) {
      return null;
    }
  }
}

/// Shadow removal helper.
class ShadowRemover {
  /// Remove shadows from document image using morphological operations.
  static img.Image removeShadows(img.Image image) {
    // Convert to grayscale
    final gray = _toGrayscale(image);

    // Estimate background using morphological closing
    final background = _morphologicalClosing(gray, kernelSize: 21);

    // Subtract background
    final result = img.Image(width: image.width, height: image.height);
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = gray.getPixel(x, y);
        final bg = background.getPixel(x, y);
        final diff = pixel.r.toInt() - bg.r.toInt() + 128;
        final corrected = diff.clamp(0, 255).toInt();
        result.setPixelRgba(x, y, corrected, corrected, corrected, 255);
      }
    }

    return result;
  }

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

  static img.Image _morphologicalClosing(img.Image image, {required int kernelSize}) {
    // Closing = Dilation followed by Erosion
    final dilated = _dilate(image, kernelSize);
    return _erode(dilated, kernelSize);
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
}

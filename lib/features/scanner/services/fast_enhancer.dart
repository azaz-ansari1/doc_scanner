import 'dart:io';
import 'dart:math';
import 'package:image/image.dart' as img;
import 'package:uuid/uuid.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

/// Fast document enhancement — optimized for speed.
/// Skips heavy operations, focuses on visible improvement.
class FastEnhancer {
  /// Enhancement presets.
  static const String auto = 'auto';
  static const String original = 'original';
  static const String bw = 'bw';
  static const String color = 'color';
  static const String sharp = 'sharp';

  /// Process image with selected preset. Returns output path.
  static Future<String> process(
    String imagePath, {
    String mode = auto,
    List<List<double>>? corners,
  }) async {
    final bytes = await File(imagePath).readAsBytes();
    var image = img.decodeImage(bytes);
    if (image == null) return imagePath;

    // Resize for faster processing if too large
    if (image.width > 2000 || image.height > 2000) {
      image = img.copyResize(image,
        width: image.width > image.height ? 2000 : null,
        height: image.height > image.width ? 2000 : null,
      );
    }

    // Apply perspective if corners provided
    if (corners != null && corners.length == 4) {
      image = _perspectiveWarp(image, corners);
    }

    // Apply enhancement
    switch (mode) {
      case original:
        break;
      case bw:
        image = _fastBw(image);
        break;
      case color:
        image = _fastColor(image);
        break;
      case sharp:
        image = _fastSharpen(image);
        break;
      case auto:
      default:
        image = _fastAuto(image);
        break;
    }

    return _save(image);
  }

  // ─── Fast Enhancement Methods ───

  /// Auto: simple brightness/contrast adjustment.
  static img.Image _fastAuto(img.Image image) {
    // Just adjust levels — fast and effective
    return _adjustLevels(image);
  }

  /// B&W: convert to grayscale + threshold.
  static img.Image _fastBw(img.Image image) {
    final result = img.Image(width: image.width, height: image.height);

    // Compute average brightness for adaptive threshold
    int totalBrightness = 0;
    int sampleCount = 0;
    for (int y = 0; y < image.height; y += 5) {
      for (int x = 0; x < image.width; x += 5) {
        final p = image.getPixel(x, y);
        totalBrightness += ((p.r + p.g + p.b) / 3).toInt();
        sampleCount++;
      }
    }
    final threshold = totalBrightness ~/ max(1, sampleCount);

    // Convert to B&W
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final p = image.getPixel(x, y);
        final gray = ((p.r + p.g + p.b) / 3).toInt();
        final val = gray > threshold ? 255 : 0;
        result.setPixelRgba(x, y, val, val, val, 255);
      }
    }

    return result;
  }

  /// Color: boost contrast and saturation.
  static img.Image _fastColor(img.Image image) {
    return _adjustLevels(image, contrastBoost: 1.2);
  }

  /// Sharpen: simple unsharp mask.
  static img.Image _fastSharpen(img.Image image) {
    // Very fast 3x3 sharpen
    final kernel = [
      [0, -1, 0],
      [-1, 5, -1],
      [0, -1, 0],
    ];

    final result = img.Image(width: image.width, height: image.height);

    for (int y = 1; y < image.height - 1; y++) {
      for (int x = 1; x < image.width - 1; x++) {
        int r = 0, g = 0, b = 0;
        for (int ky = -1; ky <= 1; ky++) {
          for (int kx = -1; kx <= 1; kx++) {
            final p = image.getPixel(x + kx, y + ky);
            final w = kernel[ky + 1][kx + 1];
            r += (p.r * w).toInt();
            g += (p.g * w).toInt();
            b += (p.b * w).toInt();
          }
        }
        result.setPixelRgba(x, y, r.clamp(0, 255), g.clamp(0, 255), b.clamp(0, 255), 255);
      }
    }

    return result;
  }

  // ─── Helpers ───

  /// Fast levels adjustment (brightness + contrast).
  static img.Image _adjustLevels(img.Image image, {double contrastBoost = 1.1}) {
    final result = img.Image(width: image.width, height: image.height);

    // Find min/max for auto levels
    int minR = 255, maxR = 0;
    int minG = 255, maxG = 0;
    int minB = 255, maxB = 0;

    for (int y = 0; y < image.height; y += 3) {
      for (int x = 0; x < image.width; x += 3) {
        final p = image.getPixel(x, y);
        if (p.r < minR) minR = p.r.toInt();
        if (p.r > maxR) maxR = p.r.toInt();
        if (p.g < minG) minG = p.g.toInt();
        if (p.g > maxG) maxG = p.g.toInt();
        if (p.b < minB) minB = p.b.toInt();
        if (p.b > maxB) maxB = p.b.toInt();
      }
    }

    // Apply auto levels with contrast boost
    final rangeR = max(1, maxR - minR);
    final rangeG = max(1, maxG - minG);
    final rangeB = max(1, maxB - minB);

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final p = image.getPixel(x, y);

        var r = ((p.r - minR) / rangeR * 255 * contrastBoost).toInt().clamp(0, 255);
        var g = ((p.g - minG) / rangeG * 255 * contrastBoost).toInt().clamp(0, 255);
        var b = ((p.b - minB) / rangeB * 255 * contrastBoost).toInt().clamp(0, 255);

        result.setPixelRgba(x, y, r, g, b, 255);
      }
    }

    return result;
  }

  /// Fast perspective warp using bilinear interpolation.
  static img.Image _perspectiveWarp(img.Image image, List<List<double>> corners) {
    // Calculate output size
    final wTop = _dist(corners[0], corners[1]);
    final wBot = _dist(corners[3], corners[2]);
    final hLeft = _dist(corners[0], corners[3]);
    final hRight = _dist(corners[1], corners[2]);
    final outW = min(max(wTop, wBot).toInt(), 2000);
    final outH = min(max(hLeft, hRight).toInt(), 2000);

    if (outW <= 0 || outH <= 0) return image;

    final result = img.Image(width: outW, height: outH);

    // Compute inverse homography
    final h = _computeHomography(corners, outW, outH);
    if (h == null) return image;
    final hInv = _invertMatrix(h);
    if (hInv == null) return image;

    for (int y = 0; y < outH; y++) {
      for (int x = 0; x < outW; x++) {
        final src = _transformPoint(hInv, x.toDouble(), y.toDouble());
        if (src != null && src[0] >= 0 && src[0] < image.width - 1 &&
            src[1] >= 0 && src[1] < image.height - 1) {
          final px = _bilinear(image, src[0], src[1]);
          result.setPixelRgba(x, y, px[0], px[1], px[2], 255);
        }
      }
    }

    return result;
  }

  // ─── Math Helpers ───

  static double _dist(List<double> a, List<double> b) =>
      sqrt(pow(a[0] - b[0], 2) + pow(a[1] - b[1], 2));

  static List<int> _bilinear(img.Image img, double x, double y) {
    final x0 = x.toInt(), y0 = y.toInt();
    final x1 = min(x0 + 1, img.width - 1);
    final y1 = min(y0 + 1, img.height - 1);
    final fx = x - x0, fy = y - y0;

    final p00 = img.getPixel(x0, y0);
    final p10 = img.getPixel(x1, y0);
    final p01 = img.getPixel(x0, y1);
    final p11 = img.getPixel(x1, y1);

    return [
      (p00.r * (1 - fx) * (1 - fy) + p10.r * fx * (1 - fy) + p01.r * (1 - fx) * fy + p11.r * fx * fy).clamp(0, 255).toInt(),
      (p00.g * (1 - fx) * (1 - fy) + p10.g * fx * (1 - fy) + p01.g * (1 - fx) * fy + p11.g * fx * fy).clamp(0, 255).toInt(),
      (p00.b * (1 - fx) * (1 - fy) + p10.b * fx * (1 - fy) + p01.b * (1 - fx) * fy + p11.b * fx * fy).clamp(0, 255).toInt(),
    ];
  }

  static List<List<double>>? _computeHomography(List<List<double>> src, int outW, int outH) {
    final dst = [[0.0, 0.0], [outW - 1.0, 0.0], [outW - 1.0, outH - 1.0], [0.0, outH - 1.0]];
    final a = List<List<double>>.generate(8, (_) => List<double>.filled(8, 0));
    final b = List<double>.filled(8, 0);

    for (int i = 0; i < 4; i++) {
      final sx = src[i][0], sy = src[i][1], dx = dst[i][0], dy = dst[i][1];
      a[i * 2] = [sx, sy, 1, 0, 0, 0, -dx * sx, -dx * sy];
      a[i * 2 + 1] = [0, 0, 0, sx, sy, 1, -dy * sx, -dy * sy];
      b[i * 2] = dx;
      b[i * 2 + 1] = dy;
    }

    final result = _solve(a, b);
    if (result == null) return null;
    return [[result[0], result[1], result[2]], [result[3], result[4], result[5]], [result[6], result[7], 1.0]];
  }

  static List<double>? _solve(List<List<double>> a, List<double> b) {
    final n = b.length;
    final aug = List<List<double>>.generate(n, (i) => [...a[i], b[i]]);

    for (int col = 0; col < n; col++) {
      int maxRow = col;
      for (int row = col + 1; row < n; row++) {
        if (aug[row][col].abs() > aug[maxRow][col].abs()) maxRow = row;
      }
      final tmp = aug[col]; aug[col] = aug[maxRow]; aug[maxRow] = tmp;
      if (aug[col][col].abs() < 1e-10) return null;
      for (int row = col + 1; row < n; row++) {
        final f = aug[row][col] / aug[col][col];
        for (int j = col; j <= n; j++) {
          aug[row][j] -= f * aug[col][j];
        }
      }
    }

    final x = List<double>.filled(n, 0);
    for (int i = n - 1; i >= 0; i--) {
      x[i] = aug[i][n];
      for (int j = i + 1; j < n; j++) {
        x[i] -= aug[i][j] * x[j];
      }
      x[i] /= aug[i][i];
    }
    return x;
  }

  static List<List<double>>? _invertMatrix(List<List<double>> m) {
    final n = m.length;
    final aug = List<List<double>>.generate(n, (i) => [...m[i], ...List<double>.filled(n, 0)]);
    for (int i = 0; i < n; i++) {
      aug[i][n + i] = 1;
    }

    for (int col = 0; col < n; col++) {
      int maxRow = col;
      for (int row = col + 1; row < n; row++) {
        if (aug[row][col].abs() > aug[maxRow][col].abs()) maxRow = row;
      }
      final tmp = aug[col]; aug[col] = aug[maxRow]; aug[maxRow] = tmp;
      if (aug[col][col].abs() < 1e-10) return null;
      final pivot = aug[col][col];
      for (int j = 0; j < 2 * n; j++) {
        aug[col][j] /= pivot;
      }
      for (int row = 0; row < n; row++) {
        if (row == col) continue;
        final f = aug[row][col];
        for (int j = 0; j < 2 * n; j++) {
          aug[row][j] -= f * aug[col][j];
        }
      }
    }

    return List.generate(n, (i) => aug[i].sublist(n));
  }

  static List<double>? _transformPoint(List<List<double>> m, double x, double y) {
    final w = m[2][0] * x + m[2][1] * y + m[2][2];
    if (w.abs() < 1e-10) return null;
    return [(m[0][0] * x + m[0][1] * y + m[0][2]) / w, (m[1][0] * x + m[1][1] * y + m[1][2]) / w];
  }

  static Future<String> _save(img.Image image) async {
    final dir = await getTemporaryDirectory();
    final path = p.join(dir.path, 'ENH_${const Uuid().v4()}.jpg');
    await File(path).writeAsBytes(img.encodeJpg(image, quality: 90));
    return path;
  }
}

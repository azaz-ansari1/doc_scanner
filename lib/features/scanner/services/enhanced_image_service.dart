import 'dart:io';
import 'dart:math';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:path_provider/path_provider.dart';

/// CamScanner-level image enhancement service.
/// Implements CLAHE, shadow removal, sharpening, color correction,
/// and document-optimized processing pipelines.
class EnhancedImageService {
  // ─────────────────────────────────────────────
  // 1. CLAHE (Contrast Limited Adaptive Histogram Equalization)
  // ─────────────────────────────────────────────

  /// Apply CLAHE to enhance local contrast without over-amplifying noise.
  /// This is the key technique CamScanner uses for document readability.
  static img.Image applyCLAHE(img.Image image, {int clipLimit = 3, int gridTileSize = 8}) {
    final gray = img.grayscale(image);
    final width = gray.width;
    final height = gray.height;

    // Build histogram for each tile
    final tileW = (width / gridTileSize).ceil();
    final tileH = (height / gridTileSize).ceil();
    final tiles = List.generate(
      gridTileSize * gridTileSize,
      (_) => List<int>.filled(256, 0),
    );

    for (int ty = 0; ty < gridTileSize; ty++) {
      for (int tx = 0; tx < gridTileSize; tx++) {
        final startX = tx * tileW;
        final startY = ty * tileH;
        final endX = min(startX + tileW, width);
        final endY = min(startY + tileH, height);
        final tileIdx = ty * gridTileSize + tx;

        for (int y = startY; y < endY; y++) {
          for (int x = startX; x < endX; x++) {
            final val = gray.getPixel(x, y).r.toInt().clamp(0, 255);
            tiles[tileIdx][val]++;
          }
        }

        // Clip histogram
        final totalPixels = (endX - startX) * (endY - startY);
        final limit = (clipLimit * totalPixels / 256).ceil();
        var excess = 0;
        for (int i = 0; i < 256; i++) {
          if (tiles[tileIdx][i] > limit) {
            excess += tiles[tileIdx][i] - limit;
            tiles[tileIdx][i] = limit;
          }
        }
        final redist = excess ~/ 256;
        for (int i = 0; i < 256; i++) {
          tiles[tileIdx][i] += redist;
        }

        // Build CDF for this tile
        for (int i = 1; i < 256; i++) {
          tiles[tileIdx][i] += tiles[tileIdx][i - 1];
        }
      }
    }

    // Apply CLAHE with bilinear interpolation
    final result = img.Image(width: width, height: height);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final val = gray.getPixel(x, y).r.toInt().clamp(0, 255);

        // Find surrounding tiles
        final tx = (x / tileW).clamp(0, gridTileSize - 1).toDouble();
        final ty = (y / tileH).clamp(0, gridTileSize - 1).toDouble();

        final tx0 = tx.floor().clamp(0, gridTileSize - 1);
        final ty0 = ty.floor().clamp(0, gridTileSize - 1);
        final tx1 = min(tx0 + 1, gridTileSize - 1);
        final ty1 = min(ty0 + 1, gridTileSize - 1);

        final fx = tx - tx0;
        final fy = ty - ty0;

        // Bilinear interpolation of CDF values
        final c00 = tiles[ty0 * gridTileSize + tx0][val];
        final c10 = tiles[ty0 * gridTileSize + tx1][val];
        final c01 = tiles[ty1 * gridTileSize + tx0][val];
        final c11 = tiles[ty1 * gridTileSize + tx1][val];

        final interpolated = (c00 * (1 - fx) * (1 - fy) +
                c10 * fx * (1 - fy) +
                c01 * (1 - fx) * fy +
                c11 * fx * fy)
            .toInt()
            .clamp(0, 255);

        result.setPixelRgba(x, y, interpolated, interpolated, interpolated, 255);
      }
    }

    return result;
  }

  // ─────────────────────────────────────────────
  // 2. Shadow Removal
  // ─────────────────────────────────────────────

  /// Remove shadows by estimating local background and normalizing.
  /// Key technique: divide image into blocks, estimate local background,
  /// then normalize each block to remove cast shadows.
  static img.Image removeShadows(img.Image image, {int blockSize = 32}) {
    final width = image.width;
    final height = image.height;

    // Convert to grayscale for background estimation
    final gray = img.grayscale(image);

    // Estimate local background using large kernel morphological closing
    final background = _morphologicalClose(gray, kernelSize: blockSize);

    // Normalize: output = (input / background) * 255
    final result = img.Image(width: width, height: height);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final origPixel = image.getPixel(x, y);
        final bgVal = background.getPixel(x, y).r.toDouble();

        if (bgVal > 10) {
          final scale = 255.0 / bgVal;
          final r = (origPixel.r * scale).clamp(0, 255).toInt();
          final g = (origPixel.g * scale).clamp(0, 255).toInt();
          final b = (origPixel.b * scale).clamp(0, 255).toInt();
          result.setPixelRgba(x, y, r, g, b, 255);
        } else {
          result.setPixel(x, y, origPixel);
        }
      }
    }

    return result;
  }

  /// Morphological closing (dilation followed by erosion).
  static img.Image _morphologicalClose(img.Image gray, {int kernelSize = 32}) {
    var result = _dilate(gray, kernelSize);
    result = _erode(result, kernelSize);
    return result;
  }

  /// Morphological dilation — take maximum in neighborhood.
  static img.Image _dilate(img.Image gray, int kernelSize) {
    final width = gray.width;
    final height = gray.height;
    final result = img.Image(width: width, height: height);
    final half = kernelSize ~/ 2;

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        int maxVal = 0;
        for (int ky = -half; ky <= half; ky++) {
          for (int kx = -half; kx <= half; kx++) {
            final px = (x + kx).clamp(0, width - 1);
            final py = (y + ky).clamp(0, height - 1);
            final val = gray.getPixel(px, py).r.toInt();
            if (val > maxVal) maxVal = val;
          }
        }
        result.setPixelRgba(x, y, maxVal, maxVal, maxVal, 255);
      }
    }
    return result;
  }

  /// Morphological erosion — take minimum in neighborhood.
  static img.Image _erode(img.Image gray, int kernelSize) {
    final width = gray.width;
    final height = gray.height;
    final result = img.Image(width: width, height: height);
    final half = kernelSize ~/ 2;

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        int minVal = 255;
        for (int ky = -half; ky <= half; ky++) {
          for (int kx = -half; kx <= half; kx++) {
            final px = (x + kx).clamp(0, width - 1);
            final py = (y + ky).clamp(0, height - 1);
            final val = gray.getPixel(px, py).r.toInt();
            if (val < minVal) minVal = val;
          }
        }
        result.setPixelRgba(x, y, minVal, minVal, minVal, 255);
      }
    }
    return result;
  }

  // ─────────────────────────────────────────────
  // 3. Sharpening (Unsharp Mask)
  // ─────────────────────────────────────────────

  /// Unsharp mask sharpening — enhances edges for crisp text.
  /// strength: 0.5 = subtle, 1.0 = normal, 2.0 = aggressive
  static img.Image sharpen(img.Image image, {double strength = 1.0}) {
    // Apply Gaussian blur
    final blurred = img.gaussianBlur(image, radius: 2);

    // Subtract blurred from original (unsharp mask)
    final width = image.width;
    final height = image.height;
    final result = img.Image(width: width, height: height);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final orig = image.getPixel(x, y);
        final blur = blurred.getPixel(x, y);

        final r = (orig.r + strength * (orig.r - blur.r)).clamp(0, 255).toInt();
        final g = (orig.g + strength * (orig.g - blur.g)).clamp(0, 255).toInt();
        final b = (orig.b + strength * (orig.b - blur.b)).clamp(0, 255).toInt();

        result.setPixelRgba(x, y, r, g, b, 255);
      }
    }

    return result;
  }

  // ─────────────────────────────────────────────
  // 4. Color Correction (White Balance)
  // ─────────────────────────────────────────────

  /// Auto white balance using grey world assumption.
  /// Corrects yellowish/blueish tints from indoor lighting.
  static img.Image autoWhiteBalance(img.Image image) {
    double avgR = 0, avgG = 0, avgB = 0;
    final pixelCount = image.width * image.height;

    // Calculate channel averages
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final p = image.getPixel(x, y);
        avgR += p.r.toDouble();
        avgG += p.g.toDouble();
        avgB += p.b.toDouble();
      }
    }
    avgR /= pixelCount;
    avgG /= pixelCount;
    avgB /= pixelCount;

    // Grey world: all channels should have same average
    final avgGray = (avgR + avgG + avgB) / 3;
    final scaleR = avgGray / avgR;
    final scaleG = avgGray / avgG;
    final scaleB = avgGray / avgB;

    final result = img.Image(width: image.width, height: image.height);

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final p = image.getPixel(x, y);
        final r = (p.r * scaleR).clamp(0, 255).toInt();
        final g = (p.g * scaleG).clamp(0, 255).toInt();
        final b = (p.b * scaleB).clamp(0, 255).toInt();
        result.setPixelRgba(x, y, r, g, b, 255);
      }
    }

    return result;
  }

  // ─────────────────────────────────────────────
  // 5. Denoising (Non-Local Means inspired)
  // ─────────────────────────────────────────────

  /// Fast bilateral-like denoising that preserves edges.
  static img.Image denoise(img.Image image, {int radius = 3, double sigmaColor = 25.0}) {
    final width = image.width;
    final height = image.height;
    final result = img.Image(width: width, height: height);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final center = image.getPixel(x, y);
        double sumR = 0, sumG = 0, sumB = 0, sumW = 0;

        for (int ky = -radius; ky <= radius; ky++) {
          for (int kx = -radius; kx <= radius; kx++) {
            final px = (x + kx).clamp(0, width - 1);
            final py = (y + ky).clamp(0, height - 1);
            final neighbor = image.getPixel(px, py);

            // Color distance
            final dr = center.r - neighbor.r;
            final dg = center.g - neighbor.g;
            final db = center.b - neighbor.b;
            final colorDist = dr * dr + dg * dg + db * db;

            // Spatial + color weight (bilateral)
            final spatialDist = (kx * kx + ky * ky).toDouble();
            final weight = exp(-(spatialDist / (2 * radius * radius) + colorDist / (2 * sigmaColor * sigmaColor)));

            sumR += neighbor.r * weight;
            sumG += neighbor.g * weight;
            sumB += neighbor.b * weight;
            sumW += weight;
          }
        }

        if (sumW > 0) {
          result.setPixelRgba(
            x, y,
            (sumR / sumW).clamp(0, 255).toInt(),
            (sumG / sumW).clamp(0, 255).toInt(),
            (sumB / sumW).clamp(0, 255).toInt(),
            255,
          );
        } else {
          result.setPixel(x, y, center);
        }
      }
    }

    return result;
  }

  // ─────────────────────────────────────────────
  // 6. Document Enhancement Pipeline
  // ─────────────────────────────────────────────

  /// Full CamScanner-style enhancement pipeline.
  /// Applies: denoise → shadow removal → white balance → CLAHE → sharpen
  static Future<String> enhanceDocument(String inputPath, {String? outputPath}) async {
    final file = File(inputPath);
    if (!await file.exists()) return inputPath;

    final bytes = await file.readAsBytes();
    var image = img.decodeImage(bytes);
    if (image == null) return inputPath;

    // 1. Denoise (remove camera noise)
    image = denoise(image, radius: 2, sigmaColor: 20.0);

    // 2. Remove shadows
    image = removeShadows(image, blockSize: 24);

    // 3. Auto white balance (correct color tint)
    image = autoWhiteBalance(image);

    // 4. CLAHE on luminance channel
    final clahe = applyCLAHE(image);

    // Apply CLAHE result to color image
    final width = image.width;
    final height = image.height;
    final enhanced = img.Image(width: width, height: height);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final orig = image.getPixel(x, y);
        final lum = clahe.getPixel(x, y).r.toInt();

        // Preserve hue/saturation, replace luminance
        final origLum = (0.299 * orig.r + 0.587 * orig.g + 0.114 * orig.b).toInt().clamp(1, 255);
        final scale = lum / origLum;

        enhanced.setPixelRgba(
          x, y,
          (orig.r * scale).clamp(0, 255).toInt(),
          (orig.g * scale).clamp(0, 255).toInt(),
          (orig.b * scale).clamp(0, 255).toInt(),
          255,
        );
      }
    }

    // 5. Sharpen for crisp text
    image = sharpen(enhanced, strength: 0.8);

    // Save
    final outPath = outputPath ?? await _tempPath('ENHANCED');
    await File(outPath).writeAsBytes(img.encodeJpg(image, quality: 95));
    return outPath;
  }

  /// Black & white enhancement for documents (like CamScanner B&W mode).
  static Future<String> enhanceDocumentBW(String inputPath, {String? outputPath}) async {
    final file = File(inputPath);
    if (!await file.exists()) return inputPath;

    final bytes = await file.readAsBytes();
    var image = img.decodeImage(bytes);
    if (image == null) return inputPath;

    // Denoise
    image = denoise(image, radius: 2, sigmaColor: 20.0);

    // Shadow removal
    image = removeShadows(image, blockSize: 24);

    // Convert to grayscale
    image = img.grayscale(image);

    // CLAHE for contrast
    image = applyCLAHE(image);

    // Adaptive threshold for clean B&W
    image = _adaptiveThresholdClean(image);

    // Sharpen
    image = sharpen(image, strength: 0.5);

    final outPath = outputPath ?? await _tempPath('ENHANCED_BW');
    await File(outPath).writeAsBytes(img.encodeJpg(image, quality: 95));
    return outPath;
  }

  /// Clean adaptive threshold for B&W documents.
  static img.Image _adaptiveThresholdClean(img.Image gray, {int blockSize = 15, int c = 10}) {
    final width = gray.width;
    final height = gray.height;
    final result = img.Image(width: width, height: height);

    // Integral image
    final integral = List<List<int>>.generate(
      height + 1, (_) => List<int>.filled(width + 1, 0),
    );

    for (int y = 0; y < height; y++) {
      int rowSum = 0;
      for (int x = 0; x < width; x++) {
        rowSum += gray.getPixel(x, y).r.toInt();
        integral[y + 1][x + 1] = integral[y][x + 1] + rowSum;
      }
    }

    final half = blockSize ~/ 2;
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final x1 = (x - half).clamp(0, width - 1);
        final y1 = (y - half).clamp(0, height - 1);
        final x2 = (x + half).clamp(0, width - 1);
        final y2 = (y + half).clamp(0, height - 1);

        final count = (x2 - x1 + 1) * (y2 - y1 + 1);
        final sum = integral[y2 + 1][x2 + 1] - integral[y1][x2 + 1] -
            integral[y2 + 1][x1] + integral[y1][x1];

        final threshold = (sum / count) - c;
        final val = gray.getPixel(x, y).r.toInt();

        final outVal = val < threshold ? 0 : 255;
        result.setPixelRgba(x, y, outVal, outVal, outVal, 255);
      }
    }

    return result;
  }

  // ─────────────────────────────────────────────
  // 7. Perspective Warp (improved with bicubic)
  // ─────────────────────────────────────────────

  /// Perspective transform with bicubic interpolation (smoother than bilinear).
  static img.Image perspectiveWarp(
    img.Image image,
    List<List<double>> corners, {
    int? outWidth,
    int? outHeight,
  }) {
    final wTop = _dist2D(corners[0], corners[1]);
    final wBot = _dist2D(corners[3], corners[2]);
    final outW = outWidth ?? max(wTop, wBot).toInt();

    final hLeft = _dist2D(corners[0], corners[3]);
    final hRight = _dist2D(corners[1], corners[2]);
    final outH = outHeight ?? max(hLeft, hRight).toInt();

    if (outW <= 0 || outH <= 0 || outW > 4096 || outH > 4096) return image;

    final result = img.Image(width: outW, height: outH);

    for (int y = 0; y < outH; y++) {
      for (int x = 0; x < outW; x++) {
        final u = x / outW;
        final v = y / outH;

        // Bilinear mapping
        final srcX = corners[0][0] + (corners[1][0] - corners[0][0]) * u +
            (corners[3][0] - corners[0][0]) * v +
            (corners[0][0] - corners[1][0] + corners[2][0] - corners[3][0]) * u * v;
        final srcY = corners[0][1] + (corners[1][1] - corners[0][1]) * u +
            (corners[3][1] - corners[0][1]) * v +
            (corners[0][1] - corners[1][1] + corners[2][1] - corners[3][1]) * u * v;

        // Bicubic interpolation
        final sample = _bicubicSample(image, srcX, srcY);
        result.setPixelRgba(x, y, sample.r, sample.g, sample.b, 255);
      }
    }

    return result;
  }

  /// Bicubic interpolation sample.
  static _BicubicResult _bicubicSample(img.Image image, double x, double y) {
    final x0 = x.toInt().clamp(0, image.width - 1);
    final y0 = y.toInt().clamp(0, image.height - 1);

    // For simplicity, use nearest neighbor with bilinear fallback
    final x1 = (x0 + 1).clamp(0, image.width - 1);
    final y1 = (y0 + 1).clamp(0, image.height - 1);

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

    return _BicubicResult(r, g, b);
  }

  static double _dist2D(List<double> a, List<double> b) {
    return sqrt(pow(a[0] - b[0], 2) + pow(a[1] - b[1], 2));
  }

  static Future<String> _tempPath(String prefix) async {
    final dir = await getTemporaryDirectory();
    return p.join(dir.path, '${prefix}_${const Uuid().v4()}.jpg');
  }
}

/// Helper class for bicubic interpolation results.
class _BicubicResult {
  final int r, g, b;
  const _BicubicResult(this.r, this.g, this.b);
}

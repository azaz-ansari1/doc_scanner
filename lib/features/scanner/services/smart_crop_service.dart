import 'dart:io';
import 'dart:math';
import 'package:image/image.dart' as img;
import 'package:uuid/uuid.dart';
import 'package:path/path.dart' as p;

/// Smart crop service with automatic document edge detection.
/// Uses image processing to find document boundaries like CamScanner.
class SmartCropService {
  /// Detect document edges and return the cropped image path.
  /// Returns the original image path if detection fails.
  static Future<String> autoCrop(String imagePath) async {
    try {
      final file = File(imagePath);
      if (!await file.exists()) return imagePath;

      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) return imagePath;

      // Find document corners using edge detection
      final corners = _findDocumentCorners(image);
      if (corners == null) return imagePath;

      // Apply perspective transform to straighten the document
      final cropped = _perspectiveTransform(image, corners);

      // Save cropped image
      final tempDir = Directory.systemTemp;
      final fileName = 'CROP_${const Uuid().v4()}.jpg';
      final outputPath = p.join(tempDir.path, fileName);
      await File(outputPath).writeAsBytes(img.encodeJpg(cropped, quality: 95));

      return outputPath;
    } catch (e) {
      return imagePath;
    }
  }

  /// Find the four corners of the document in the image.
  static List<Offset>? _findDocumentCorners(img.Image image) {
    // Step 1: Convert to grayscale
    final gray = img.grayscale(image);

    // Step 2: Apply Gaussian blur to reduce noise
    final blurred = img.gaussianBlur(gray, radius: 3);

    // Step 3: Apply adaptive thresholding to get binary image
    final binary = _adaptiveThreshold(blurred, blockSize: 15, c: 8);

    // Step 4: Find contours (simplified - find largest rectangle)
    final edges = _findLargestQuadrilateral(binary, image.width, image.height);
    if (edges == null) return null;

    // Step 5: Order corners (top-left, top-right, bottom-right, bottom-left)
    return _orderCorners(edges);
  }

  /// Adaptive thresholding - converts grayscale to binary based on local mean.
  static img.Image _adaptiveThreshold(img.Image gray,
      {int blockSize = 15, int c = 8}) {
    final width = gray.width;
    final height = gray.height;
    final result = img.Image(width: width, height: height);

    // Use integral image for fast local mean computation
    final integral = List<List<int>>.generate(
      height + 1,
      (_) => List<int>.filled(width + 1, 0),
    );

    // Build integral image
    for (int y = 0; y < height; y++) {
      int rowSum = 0;
      for (int x = 0; x < width; x++) {
        rowSum +=(gray.getPixel(x, y).r.toInt());
        integral[y + 1][x + 1] = integral[y][x + 1] + rowSum;
      }
    }

    final halfBlock = blockSize ~/ 2;

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final x1 = (x - halfBlock).clamp(0, width - 1);
        final y1 = (y - halfBlock).clamp(0, height - 1);
        final x2 = (x + halfBlock).clamp(0, width - 1);
        final y2 = (y + halfBlock).clamp(0, height - 1);

        final count = (x2 - x1 + 1) * (y2 - y1 + 1);
        final sum = integral[y2 + 1][x2 + 1] -
            integral[y1][x2 + 1] -
            integral[y2 + 1][x1] +
            integral[y1][x1];

        final threshold = (sum / count) - c;
        final pixel = gray.getPixel(x, y).r.toInt();

        if (pixel < threshold) {
          result.setPixelRgba(x, y, 0, 0, 0, 255); // Black (edge)
        } else {
          result.setPixelRgba(x, y, 255, 255, 255, 255); // White (background)
        }
      }
    }

    return result;
  }

  /// Find the largest quadrilateral in the binary image.
  static List<Offset>? _findLargestQuadrilateral(
      img.Image binary, int width, int height) {
    // Find edge pixels
    final edgePoints = <Offset>[];
    final step = max(1, min(width, height) ~/ 200); // Sample for speed

    for (int y = 0; y < height; y += step) {
      for (int x = 0; x < width; x += step) {
        final pixel = binary.getPixel(x, y).r.toInt();
        if (pixel < 128) {
          // Dark pixel = edge
          edgePoints.add(Offset(x.toDouble(), y.toDouble()));
        }
      }
    }

    if (edgePoints.length < 4) return null;

    // Find convex hull
    final hull = _convexHull(edgePoints);
    if (hull.length < 4) return null;

    // Find the largest inscribed quadrilateral
    return _largestQuadrilateral(hull, width, height);
  }

  /// Compute convex hull using Andrew's monotone chain algorithm.
  static List<Offset> _convexHull(List<Offset> points) {
    if (points.length <= 1) return points;

    // Sort points
    points.sort((a, b) {
      if (a.dx != b.dx) return a.dx.compareTo(b.dx);
      return a.dy.compareTo(b.dy);
    });

    final lower = <Offset>[];
    for (final p in points) {
      while (lower.length >= 2 &&
          _cross(lower[lower.length - 2], lower.last, p) <= 0) {
        lower.removeLast();
      }
      lower.add(p);
    }

    final upper = <Offset>[];
    for (int i = points.length - 1; i >= 0; i--) {
      final p = points[i];
      while (upper.length >= 2 &&
          _cross(upper[upper.length - 2], upper.last, p) <= 0) {
        upper.removeLast();
      }
      upper.add(p);
    }

    lower.removeLast();
    upper.removeLast();
    return lower + upper;
  }

  static double _cross(Offset o, Offset a, Offset b) {
    return (a.dx - o.dx) * (b.dy - o.dy) - (a.dy - o.dy) * (b.dx - o.dx);
  }

  /// Find the largest quadrilateral from convex hull points.
  static List<Offset>? _largestQuadrilateral(
      List<Offset> hull, int width, int height) {
    if (hull.length == 4) return hull;

    // If we have more points, find the 4 that form the largest area
    double maxArea = 0;
    List<Offset>? bestQuad;

    // For performance, sample if too many points
    final sampledHull = hull.length > 50
        ? hull.take(50).toList()
        : hull;

    for (int i = 0; i < sampledHull.length; i++) {
      for (int j = i + 1; j < sampledHull.length; j++) {
        for (int k = j + 1; k < sampledHull.length; k++) {
          for (int l = k + 1; l < sampledHull.length; l++) {
            final quad = [
              sampledHull[i],
              sampledHull[j],
              sampledHull[k],
              sampledHull[l],
            ];
            final area = _quadrilateralArea(quad);
            if (area > maxArea) {
              maxArea = area;
              bestQuad = quad;
            }
          }
        }
      }
    }

    // Fallback: use the 4 corners of the image's edge region
    if (bestQuad == null || maxArea < (width * height * 0.1)) {
      final margin = min(width, height) * 0.05;
      return [
        Offset(margin, margin),
        Offset(width - margin, margin),
        Offset(width - margin, height - margin),
        Offset(margin, height - margin),
      ];
    }

    return bestQuad;
  }

  static double _quadrilateralArea(List<Offset> quad) {
    // Shoelace formula
    double area = 0;
    for (int i = 0; i < 4; i++) {
      final j = (i + 1) % 4;
      area += quad[i].dx * quad[j].dy;
      area -= quad[j].dx * quad[i].dy;
    }
    return area.abs() / 2;
  }

  /// Order corners: top-left, top-right, bottom-right, bottom-left.
  static List<Offset> _orderCorners(List<Offset> corners) {
    // Sort by sum (x+y) to find top-left and bottom-right
    final sorted = List<Offset>.from(corners);
    sorted.sort((a, b) => (a.dx + a.dy).compareTo(b.dx + b.dy));

    final topLeft = sorted[0];
    final bottomRight = sorted.last;

    // Sort remaining by difference (x-y) to find top-right and bottom-left
    final remaining = sorted.sublist(1, sorted.length - 1);
    remaining.sort((a, b) => (a.dx - a.dy).compareTo(b.dx - b.dy));

    final topRight = remaining.last;
    final bottomLeft = remaining.first;

    return [topLeft, topRight, bottomRight, bottomLeft];
  }

  /// Apply perspective transform to straighten the document.
  static img.Image _perspectiveTransform(
      img.Image image, List<Offset> corners) {
    // Calculate output dimensions based on the document shape
    final widthTop = _distance(corners[0], corners[1]);
    final widthBottom = _distance(corners[3], corners[2]);
    final width = max(widthTop, widthBottom).toInt();

    final heightLeft = _distance(corners[0], corners[3]);
    final heightRight = _distance(corners[1], corners[2]);
    final height = max(heightLeft, heightRight).toInt();

    if (width <= 0 || height <= 0 || width > 4096 || height > 4096) {
      return image;
    }

    // Simple bilinear interpolation for perspective transform
    final result = img.Image(width: width, height: height);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        // Map output coordinates to source coordinates
        final srcX = _bilinearInterpolate(
          x / width,
          y / height,
          corners[0].dx,
          corners[1].dx,
          corners[3].dx,
          corners[2].dx,
        );
        final srcY = _bilinearInterpolate(
          x / width,
          y / height,
          corners[0].dy,
          corners[1].dy,
          corners[3].dy,
          corners[2].dy,
        );

        final sx = srcX.toInt().clamp(0, image.width - 1);
        final sy = srcY.toInt().clamp(0, image.height - 1);

        result.setPixel(x, y, image.getPixel(sx, sy));
      }
    }

    return result;
  }

  static double _bilinearInterpolate(
      double x, double y, double tl, double tr, double bl, double br) {
    final top = tl + (tr - tl) * x;
    final bottom = bl + (br - bl) * x;
    return top + (bottom - top) * y;
  }

  static double _distance(Offset a, Offset b) {
    return sqrt(pow(a.dx - b.dx, 2) + pow(a.dy - b.dy, 2));
  }
}

/// Simple Offset class for internal use.
class Offset {
  final double dx;
  final double dy;
  const Offset(this.dx, this.dy);

  @override
  String toString() => 'Offset($dx, $dy)';
}

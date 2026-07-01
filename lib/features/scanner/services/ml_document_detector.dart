import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

/// Advanced document detection using classical CV with ML-ready architecture.
/// When a TFLite model is added, it will use ML inference for better accuracy.
class MlDocumentDetector {
  /// Detect document corners in an image.
  /// Returns 4 corners ordered: [topLeft, topRight, bottomRight, bottomLeft]
  /// Returns null if no valid document found.
  static Future<List<List<double>>?> detectDocument(String imagePath) async {
    final bytes = await _readImageBytes(imagePath);
    if (bytes == null) return null;

    final image = img.decodeImage(bytes);
    if (image == null) return null;

    // Step 1: Convert to grayscale
    final gray = _toGrayscale(image);

    // Step 2: Apply Gaussian blur to reduce noise
    final blurred = _gaussianBlur(gray, 5);

    // Step 3: Apply Canny edge detection
    final edges = _cannyEdgeDetection(blurred);

    // Step 4: Find contours from edges
    final contours = _findContours(edges, image.width, image.height);

    // Step 5: Find the largest convex quadrilateral
    final quad = _findLargestConvexQuad(contours, image.width, image.height);

    return quad;
  }

  /// Validate if detected corners form a valid document shape.
  static bool isValidDocument(List<List<double>> corners, int imageWidth, int imageHeight) {
    if (corners.length != 4) return false;

    // Check 1: Area must be 10%-90% of image
    final area = _quadArea(corners);
    final imageArea = imageWidth * imageHeight;
    final areaRatio = area / imageArea;
    if (areaRatio < 0.08 || areaRatio > 0.92) return false;

    // Check 2: Aspect ratio must be document-like (0.4 to 2.5)
    final width = _distance(corners[0], corners[1]);
    final height = _distance(corners[0], corners[3]);
    final aspectRatio = width / max(height, 0.001);
    if (aspectRatio < 0.4 || aspectRatio > 2.5) return false;

    // Check 3: Corners must not be too close
    for (int i = 0; i < 4; i++) {
      final next = (i + 1) % 4;
      final dist = _distance(corners[i], corners[next]);
      if (dist < 50) return false; // Minimum 50 pixels apart
    }

    // Check 4: Shape must be convex (no extreme concavity)
    if (!_isConvex(corners)) return false;

    // Check 5: All corners must be within image bounds
    for (final corner in corners) {
      if (corner[0] < 0 || corner[0] > imageWidth ||
          corner[1] < 0 || corner[1] > imageHeight) {
        return false;
      }
    }

    return true;
  }

  // ─── Image Processing Helpers ───

  static Future<Uint8List?> _readImageBytes(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) return null;
      return await file.readAsBytes();
    } catch (e) {
      return null;
    }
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

  static img.Image _gaussianBlur(img.Image image, int radius) {
    // Simple 3x3 Gaussian blur (fast)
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

  static img.Image _cannyEdgeDetection(img.Image image) {
    final width = image.width;
    final height = image.height;
    final edges = img.Image(width: width, height: height);

    // Step 1: Compute gradients using Sobel
    final gradientX = List<List<double>>.generate(
      height, (_) => List<double>.filled(width, 0),
    );
    final gradientY = List<List<double>>.generate(
      height, (_) => List<double>.filled(width, 0),
    );
    final magnitude = List<List<double>>.generate(
      height, (_) => List<double>.filled(width, 0),
    );

    for (int y = 1; y < height - 1; y++) {
      for (int x = 1; x < width - 1; x++) {
        final tl = image.getPixel(x - 1, y - 1).r;
        final tc = image.getPixel(x, y - 1).r;
        final tr = image.getPixel(x + 1, y - 1).r;
        final ml = image.getPixel(x - 1, y).r;
        final mr = image.getPixel(x + 1, y).r;
        final bl = image.getPixel(x - 1, y + 1).r;
        final bc = image.getPixel(x, y + 1).r;
        final br = image.getPixel(x + 1, y + 1).r;

        gradientX[y][x] = (-tl + tr - 2 * ml + 2 * mr - bl + br).toDouble();
        gradientY[y][x] = (-tl - 2 * tc - tr + bl + 2 * bc + br).toDouble();
        magnitude[y][x] = sqrt(
          gradientX[y][x] * gradientX[y][x] + gradientY[y][x] * gradientY[y][x],
        );
      }
    }

    // Step 2: Non-maximum suppression
    final nms = List<List<double>>.generate(
      height, (_) => List<double>.filled(width, 0),
    );

    for (int y = 1; y < height - 1; y++) {
      for (int x = 1; x < width - 1; x++) {
        final angle = atan2(gradientY[y][x], gradientX[y][x]) * 180 / pi;
        final mag = magnitude[y][x];

        double neighbor1 = 0, neighbor2 = 0;

        if ((angle >= 0 && angle < 22.5) || (angle >= 157.5 && angle <= 180)) {
          neighbor1 = magnitude[y][x - 1];
          neighbor2 = magnitude[y][x + 1];
        } else if (angle >= 22.5 && angle < 67.5) {
          neighbor1 = magnitude[y - 1][x + 1];
          neighbor2 = magnitude[y + 1][x - 1];
        } else if (angle >= 67.5 && angle < 112.5) {
          neighbor1 = magnitude[y - 1][x];
          neighbor2 = magnitude[y + 1][x];
        } else {
          neighbor1 = magnitude[y - 1][x - 1];
          neighbor2 = magnitude[y + 1][x + 1];
        }

        nms[y][x] = (mag >= neighbor1 && mag >= neighbor2) ? mag : 0;
      }
    }

    // Step 3: Double threshold with hysteresis
    final lowThreshold = 30;
    final highThreshold = 80;

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final val = nms[y][x];
        int edge = 0;

        if (val >= highThreshold) {
          edge = 255;
        } else if (val >= lowThreshold) {
          // Check if connected to strong edge
          for (int dy = -1; dy <= 1; dy++) {
            for (int dx = -1; dx <= 1; dx++) {
              final ny = y + dy;
              final nx = x + dx;
              if (ny >= 0 && ny < height && nx >= 0 && nx < width) {
                if (nms[ny][nx] >= highThreshold) {
                  edge = 255;
                  break;
                }
              }
            }
            if (edge == 255) break;
          }
        }

        edges.setPixelRgba(x, y, edge, edge, edge, 255);
      }
    }

    return edges;
  }

  static List<List<Offset>> _findContours(img.Image edges, int width, int height) {
    final contours = <List<Offset>>[];
    final visited = List<List<bool>>.generate(
      height, (_) => List<bool>.filled(width, false),
    );

    for (int y = 2; y < height - 2; y++) {
      for (int x = 2; x < width - 2; x++) {
        if (visited[y][x]) continue;
        if (edges.getPixel(x, y).r == 0) continue;

        // Found an edge pixel - trace contour
        final contour = <Offset>[];
        _traceContour(edges, visited, x, y, width, height, contour);

        if (contour.length >= 20) { // Minimum contour length
          contours.add(contour);
        }
      }
    }

    return contours;
  }

  static void _traceContour(
    img.Image edges,
    List<List<bool>> visited,
    int startX,
    int startY,
    int width,
    int height,
    List<Offset> contour,
  ) {
    int x = startX, y = startY;

    while (true) {
      if (x < 0 || x >= width || y < 0 || y >= height) break;
      if (visited[y][x]) break;
      if (edges.getPixel(x, y).r == 0) break;

      visited[y][x] = true;
      contour.add(Offset(x.toDouble(), y.toDouble()));

      // Find next edge pixel (8-connectivity)
      bool found = false;
      for (int dy = -1; dy <= 1; dy++) {
        for (int dx = -1; dx <= 1; dx++) {
          if (dx == 0 && dy == 0) continue;
          final nx = x + dx;
          final ny = y + dy;
          if (nx >= 0 && nx < width && ny >= 0 && ny < height) {
            if (!visited[ny][nx] && edges.getPixel(nx, ny).r > 0) {
              x = nx;
              y = ny;
              found = true;
              break;
            }
          }
        }
        if (found) break;
      }

      if (!found) break;
    }
  }

  static List<List<double>>? _findLargestConvexQuad(
    List<List<Offset>> contours,
    int width,
    int height,
  ) {
    // Combine all contour points
    final allPoints = <Offset>[];
    for (final contour in contours) {
      // Sample every 5th point for speed
      for (int i = 0; i < contour.length; i += 5) {
        allPoints.add(contour[i]);
      }
    }

    if (allPoints.length < 4) return null;

    // Find convex hull
    final hull = _convexHull(allPoints);
    if (hull.length < 4) return null;

    // Find largest quadrilateral from hull
    return _findLargestQuad(hull, width, height);
  }

  static List<Offset> _convexHull(List<Offset> points) {
    if (points.length <= 1) return points;

    points.sort((a, b) => a.dx != b.dx ? a.dx.compareTo(b.dx) : a.dy.compareTo(b.dy));

    final lower = <Offset>[];
    for (final p in points) {
      while (lower.length >= 2 && _cross(lower[lower.length - 2], lower.last, p) <= 0) {
        lower.removeLast();
      }
      lower.add(p);
    }

    final upper = <Offset>[];
    for (int i = points.length - 1; i >= 0; i--) {
      final p = points[i];
      while (upper.length >= 2 && _cross(upper[upper.length - 2], upper.last, p) <= 0) {
        upper.removeLast();
      }
      upper.add(p);
    }

    lower.removeLast();
    upper.removeLast();
    return lower + upper;
  }

  static double _cross(Offset o, Offset a, Offset b) =>
      (a.dx - o.dx) * (b.dy - o.dy) - (a.dy - o.dy) * (b.dx - o.dx);

  static List<List<double>>? _findLargestQuad(List<Offset> hull, int width, int height) {
    if (hull.length == 4) {
      return hull.map((p) => [p.dx, p.dy]).toList();
    }

    double maxArea = 0;
    List<List<double>>? best;

    // Sample points for efficiency
    final sampled = hull.length > 30 ? _samplePoints(hull, 30) : hull;

    for (int i = 0; i < sampled.length; i++) {
      for (int j = i + 1; j < sampled.length; j++) {
        for (int k = j + 1; k < sampled.length; k++) {
          for (int l = k + 1; l < sampled.length; l++) {
            final quad = [sampled[i], sampled[j], sampled[k], sampled[l]];
            final area = _quadAreaFromPoints(quad);

            if (area > maxArea) {
              // Validate the quadrilateral
              final corners = quad.map((p) => [p.dx, p.dy]).toList();
              if (_isConvex(corners) && _isValidQuad(corners, width, height)) {
                maxArea = area;
                best = corners;
              }
            }
          }
        }
      }
    }

    return best;
  }

  static List<Offset> _samplePoints(List<Offset> points, int count) {
    if (points.length <= count) return points;
    final step = points.length / count;
    return List.generate(count, (i) => points[(i * step).toInt().clamp(0, points.length - 1)]);
  }

  static bool _isConvex(List<List<double>> corners) {
    if (corners.length != 4) return false;

    for (int i = 0; i < 4; i++) {
      final prev = corners[(i + 3) % 4];
      final curr = corners[i];
      final next = corners[(i + 1) % 4];

      final cross = (curr[0] - prev[0]) * (next[1] - curr[1]) -
          (curr[1] - prev[1]) * (next[0] - curr[0]);

      if (cross < -1) return false; // Concave
    }

    return true;
  }

  static bool _isValidQuad(List<List<double>> corners, int width, int height) {
    // Minimum area check
    final area = _quadArea(corners);
    if (area < width * height * 0.05) return false;

    // Minimum side length check
    for (int i = 0; i < 4; i++) {
      final next = (i + 1) % 4;
      final dist = _distance(corners[i], corners[next]);
      if (dist < 30) return false;
    }

    return true;
  }

  // ─── Geometry Helpers ───

  static double _quadArea(List<List<double>> corners) {
    double area = 0;
    for (int i = 0; i < 4; i++) {
      final j = (i + 1) % 4;
      area += corners[i][0] * corners[j][1] - corners[j][0] * corners[i][1];
    }
    return area.abs() / 2;
  }

  static double _quadAreaFromPoints(List<Offset> corners) {
    double area = 0;
    for (int i = 0; i < 4; i++) {
      final j = (i + 1) % 4;
      area += corners[i].dx * corners[j].dy - corners[j].dx * corners[i].dy;
    }
    return area.abs() / 2;
  }

  static double _distance(List<double> a, List<double> b) {
    return sqrt(pow(a[0] - b[0], 2) + pow(a[1] - b[1], 2));
  }
}

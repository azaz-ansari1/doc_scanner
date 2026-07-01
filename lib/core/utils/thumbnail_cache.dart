import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/painting.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

/// In-memory LRU cache for document thumbnails.
class ThumbnailCache {
  ThumbnailCache._();
  static final ThumbnailCache instance = ThumbnailCache._();

  final Map<String, ui.Image> _memoryCache = {};
  static const int _maxMemoryItems = 50;
  final List<String> _accessOrder = [];

  /// Get a thumbnail from memory cache.
  ui.Image? getFromMemory(String filePath) {
    if (_memoryCache.containsKey(filePath)) {
      _accessOrder.remove(filePath);
      _accessOrder.add(filePath);
      return _memoryCache[filePath];
    }
    return null;
  }

  /// Store a thumbnail in memory cache.
  void putToMemory(String filePath, ui.Image image) {
    if (_memoryCache.length >= _maxMemoryItems) {
      final oldest = _accessOrder.removeAt(0);
      _memoryCache[oldest]?.dispose();
      _memoryCache.remove(oldest);
    }
    _memoryCache[filePath] = image;
    _accessOrder.add(filePath);
  }

  /// Store image bytes as thumbnail on disk.
  Future<void> saveToDisk(String filePath, List<int> bytes) async {
    final diskPath = await _diskCachePath(filePath);
    final file = File(diskPath);
    if (!await file.exists()) {
      await file.parent.create(recursive: true);
    }
    await file.writeAsBytes(bytes);
  }

  /// Load thumbnail from disk.
  Future<List<int>?> loadFromDisk(String filePath) async {
    final diskPath = await _diskCachePath(filePath);
    final file = File(diskPath);
    if (await file.exists()) {
      return await file.readAsBytes();
    }
    return null;
  }

  /// Check if a thumbnail exists on disk.
  Future<bool> existsOnDisk(String filePath) async {
    final diskPath = await _diskCachePath(filePath);
    return File(diskPath).exists();
  }

  /// Remove a thumbnail from all caches.
  Future<void> remove(String filePath) async {
    _memoryCache.remove(filePath);
    _accessOrder.remove(filePath);
    final diskPath = await _diskCachePath(filePath);
    final file = File(diskPath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Clear all caches.
  Future<void> clearAll() async {
    for (final img in _memoryCache.values) {
      img.dispose();
    }
    _memoryCache.clear();
    _accessOrder.clear();
    final cacheDir = await _thumbnailCacheDir();
    if (await cacheDir.exists()) {
      await cacheDir.delete(recursive: true);
    }
  }

  /// Get disk cache size in bytes.
  Future<int> getDiskCacheSize() async {
    final cacheDir = await _thumbnailCacheDir();
    if (!await cacheDir.exists()) return 0;
    int total = 0;
    await for (final entity in cacheDir.list(recursive: true)) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }

  Future<String> _diskCachePath(String filePath) async {
    final dir = await _thumbnailCacheDir();
    final name = p.basenameWithoutExtension(filePath);
    return '${dir.path}/$name.thumb';
  }

  Future<Directory> _thumbnailCacheDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    return Directory('${appDir.path}/thumbnails');
  }
}

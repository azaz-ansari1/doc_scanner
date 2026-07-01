import 'package:flutter/material.dart';

/// Model representing a document folder.
class Folder {
  const Folder({
    required this.id,
    required this.name,
    this.color = 0xFF2563EB,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int color;
  final DateTime createdAt;

  /// Get the color as a Flutter Color object.
  Color get folderColor => Color(color);

  /// Create a copy with optional field overrides.
  Folder copyWith({
    String? id,
    String? name,
    int? color,
    DateTime? createdAt,
  }) {
    return Folder(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Convert to Map for Hive storage.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'color': color,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Create from Map (Hive storage).
  factory Folder.fromMap(Map<dynamic, dynamic> map) {
    return Folder(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      color: map['color'] as int? ?? 0xFF2563EB,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

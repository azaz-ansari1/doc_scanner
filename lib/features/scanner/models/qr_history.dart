/// Model representing a QR/barcode scan history entry.
class QRHistory {
  const QRHistory({
    required this.id,
    required this.content,
    required this.type,
    required this.createdAt,
  });

  final String id;
  final String content;
  final String type; // QR, EAN, UPC, Code128, ISBN, etc.
  final DateTime createdAt;

  /// Create a copy with optional field overrides.
  QRHistory copyWith({
    String? id,
    String? content,
    String? type,
    DateTime? createdAt,
  }) {
    return QRHistory(
      id: id ?? this.id,
      content: content ?? this.content,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Convert to Map for Hive storage.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'type': type,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Create from Map (Hive storage).
  factory QRHistory.fromMap(Map<dynamic, dynamic> map) {
    return QRHistory(
      id: map['id'] as String? ?? '',
      content: map['content'] as String? ?? '',
      type: map['type'] as String? ?? 'QR',
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

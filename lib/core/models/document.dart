/// Model representing a scanned document.
class Document {
  const Document({
    required this.id,
    required this.title,
    required this.filePath,
    required this.thumbnailPath,
    this.folderId,
    this.pageCount = 1,
    this.fileSize = 0,
    required this.createdAt,
    required this.updatedAt,
    this.favorite = false,
    this.isDeleted = false,
  });

  final String id;
  final String title;
  final String filePath;
  final String thumbnailPath;
  final String? folderId;
  final int pageCount;
  final int fileSize;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool favorite;
  final bool isDeleted;

  /// Create a copy with optional field overrides.
  Document copyWith({
    String? id,
    String? title,
    String? filePath,
    String? thumbnailPath,
    String? folderId,
    int? pageCount,
    int? fileSize,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? favorite,
    bool? isDeleted,
  }) {
    return Document(
      id: id ?? this.id,
      title: title ?? this.title,
      filePath: filePath ?? this.filePath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      folderId: folderId ?? this.folderId,
      pageCount: pageCount ?? this.pageCount,
      fileSize: fileSize ?? this.fileSize,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      favorite: favorite ?? this.favorite,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  /// Convert to Map for Hive storage.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'filePath': filePath,
      'thumbnailPath': thumbnailPath,
      'folderId': folderId,
      'pageCount': pageCount,
      'fileSize': fileSize,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'favorite': favorite,
      'isDeleted': isDeleted,
    };
  }

  /// Create from Map (Hive storage).
  factory Document.fromMap(Map<dynamic, dynamic> map) {
    return Document(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      filePath: map['filePath'] as String? ?? '',
      thumbnailPath: map['thumbnailPath'] as String? ?? '',
      folderId: map['folderId'] as String?,
      pageCount: map['pageCount'] as int? ?? 1,
      fileSize: map['fileSize'] as int? ?? 0,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      favorite: map['favorite'] as bool? ?? false,
      isDeleted: map['isDeleted'] as bool? ?? false,
    );
  }

  /// Format file size for display.
  String get fileSizeFormatted {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

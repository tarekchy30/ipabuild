class RecoveryFileEntity {
  final String path;
  final String name;
  final String extension;
  final int size;
  final DateTime modifiedDate;
  final FileType type;
  bool isSelected;
  final String? thumbnailPath;

  RecoveryFileEntity({
    required this.path,
    required this.name,
    required this.extension,
    required this.size,
    required this.modifiedDate,
    required this.type,
    this.isSelected = false,
    this.thumbnailPath,
  });

  String get formattedSize {
    if (size < 1024) return '$size B';
    if (size < 1048576) return '${(size / 1024).toStringAsFixed(1)} KB';
    return '${(size / 1048576).toStringAsFixed(1)} MB';
  }
}

enum FileType {
  image,
  video,
  audio,
  document,
  other,
}

extension FileTypeExtension on FileType {
  String get name {
    switch (this) {
      case FileType.image: return 'Images';
      case FileType.video: return 'Videos';
      case FileType.audio: return 'Audio';
      case FileType.document: return 'Documents';
      case FileType.other: return 'Other Files';
    }
  }

  String get icon {
    switch (this) {
      case FileType.image: return '📷';
      case FileType.video: return '🎥';
      case FileType.audio: return '🎵';
      case FileType.document: return '📄';
      case FileType.other: return '📁';
    }
  }
}
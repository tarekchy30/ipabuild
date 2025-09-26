import 'package:data_recovery_app/domain/entities/recovery_file_entity.dart';

class RecoveryFile extends RecoveryFileEntity {
  RecoveryFile({
    required super.path,
    required super.name,
    required super.extension,
    required super.size,
    required super.modifiedDate,
    required super.type,
    super.isSelected = false,
    super.thumbnailPath,
  });

  factory RecoveryFile.fromJson(Map<String, dynamic> json) {
    return RecoveryFile(
      path: json['path'],
      name: json['name'],
      extension: json['extension'],
      size: json['size'],
      modifiedDate: DateTime.parse(json['modifiedDate']),
      type: FileType.values[json['type']],
      isSelected: json['isSelected'] ?? false,
      thumbnailPath: json['thumbnailPath'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'path': path,
      'name': name,
      'extension': extension,
      'size': size,
      'modifiedDate': modifiedDate.toIso8601String(),
      'type': type.index,
      'isSelected': isSelected,
      'thumbnailPath': thumbnailPath,
    };
  }
}
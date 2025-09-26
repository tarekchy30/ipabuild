import 'package:data_recovery_app/data/re/recovery_repository.dart';

import 'package:data_recovery_app/domain/entities/recovery_file_entity.dart';

class RecoveryService {
  final RecoveryRepository repository;

  RecoveryService({required this.repository});

  Future<List<RecoveryFileEntity>> scanDeletedFiles() async {
    return await repository.scanForDeletedFiles();
  }

  Future<bool> recoverFile(RecoveryFileEntity file, String destinationPath) async {
    return await repository.recoverFile(file, destinationPath);
  }

  Future<bool> recoverFiles(List<RecoveryFileEntity> files, String destinationDir) async {
    return await repository.recoverFiles(files, destinationDir);
  }
}
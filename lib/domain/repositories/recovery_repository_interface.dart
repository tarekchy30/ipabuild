import '../entities/recovery_file_entity.dart';

abstract class RecoveryRepositoryInterface {
  Future<List<RecoveryFileEntity>> scanForDeletedFiles();
  Future<bool> recoverFile(RecoveryFileEntity file, String destinationPath);
  Future<bool> recoverFiles(List<RecoveryFileEntity> files, String destinationDir);
  Future<List<RecoveryFileEntity>> getRecoveredFiles();
}
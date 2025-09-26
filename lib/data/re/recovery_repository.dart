import 'package:data_recovery_app/domain/repositories/recovery_repository_interface.dart';
import 'package:data_recovery_app/domain/entities/recovery_file_entity.dart';
import 'package:data_recovery_app/data/datasources/local_datasource.dart';

class RecoveryRepository implements RecoveryRepositoryInterface {
  final LocalDatasource localDatasource;

  RecoveryRepository({required this.localDatasource});

  @override
  Future<List<RecoveryFileEntity>> scanForDeletedFiles() async {
    return await localDatasource.scanForDeletedFiles();
  }

  @override
  Future<bool> recoverFile(RecoveryFileEntity file, String destinationPath) async {
    return await localDatasource.recoverFile(file, destinationPath);
  }

  @override
  Future<bool> recoverFiles(List<RecoveryFileEntity> files, String destinationDir) async {
    return await localDatasource.recoverFiles(files, destinationDir);
  }

  @override
  Future<List<RecoveryFileEntity>> getRecoveredFiles() async {
    return await localDatasource.getRecoveredFiles();
  }
}
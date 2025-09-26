import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:data_recovery_app/domain/entities/recovery_file_entity.dart';
import 'package:data_recovery_app/data/models/recovery_file.dart';
import 'package:data_recovery_app/core/constants/app_constants.dart';

class LocalDatasource {
 Future<List<RecoveryFileEntity>> scanForDeletedFiles() async {
    List<RecoveryFileEntity> recoveredFiles = [];
    
    try {
      _printDebug('Starting file system scan...');
      
      // Get common directories to scan
      List<Directory> directoriesToScan = await _getDirectoriesToScan();
      
      for (var directory in directoriesToScan) {
        _printDebug('Scanning directory: ${directory.path}');
        List<RecoveryFileEntity> files = await _scanDirectory(directory);
        recoveredFiles.addAll(files);
        _printDebug('Found ${files.length} files in ${directory.path}');
      }
      
      _printDebug('Total files found: ${recoveredFiles.length}');
      
    } catch (e) {
      _printDebug('Error scanning files: $e');
    }
    
    return recoveredFiles;
  }

  Future<List<Directory>> _getDirectoriesToScan() async {
    List<Directory> directories = [];
    
    try {
      // Internal storage directories
      Directory? appDir = await getApplicationDocumentsDirectory();
      if (appDir != null) directories.add(appDir);
      
      Directory? externalDir = await getExternalStorageDirectory();
      if (externalDir != null) directories.add(externalDir);
      
      // Temporary directory
      Directory tempDir = await getTemporaryDirectory();
      directories.add(tempDir);
      
      // Common Android directories (if they exist)
      List<String> commonPaths = [
        '/storage/emulated/0/',
        '/storage/emulated/0/Download',
        '/storage/emulated/0/DCIM',
        '/storage/emulated/0/Pictures',
        '/storage/emulated/0/Music',
        '/storage/emulated/0/Documents',
      ];
      
      for (String dirPath in commonPaths) {
        Directory dir = Directory(dirPath);
        if (await dir.exists()) {
          directories.add(dir);
        }
      }
      
    } catch (e) {
      _printDebug('Error getting directories: $e');
    }
    
    return directories;
  }

  Future<List<RecoveryFileEntity>> _scanDirectory(Directory dir) async {
    List<RecoveryFileEntity> files = [];
    
    try {
      if (await dir.exists()) {
        List<FileSystemEntity> entities = await dir.list(recursive: true).toList();
        
        _printDebug('Found ${entities.length} entities in ${dir.path}');
        
        for (var entity in entities) {
          if (entity is File) {
            try {
              // Check if file is accessible and has valid content
              if (await _isFileRecoverable(entity)) {
                var stat = await entity.stat();
                
                // Only include files that were modified recently (potential deleted files)
                if (_isRecentlyModified(stat.modified)) {
                  var file = RecoveryFile(
                    path: entity.path,
                    name: path.basename(entity.path),
                    extension: path.extension(entity.path).toLowerCase(),
                    size: await entity.length(),
                    modifiedDate: stat.modified,
                    type: _getFileType(entity.path),
                  );
                  files.add(file);
                }
              }
            } catch (e) {
              // File might be inaccessible - this could be a recoverable file
              _printDebug('Cannot access file: ${entity.path} - $e');
            }
          }
        }
      }
    } catch (e) {
      _printDebug('Error scanning directory ${dir.path}: $e');
    }
    
    return files;
  }

  Future<bool> _isFileRecoverable(File file) async {
    try {
      // Check if file exists and is readable
      if (!await file.exists()) return false;
      
      // Check file size (avoid empty files)
      int size = await file.length();
      if (size == 0) return false;
      
      // Check if it's a common file type
      String filePath = file.path;
      String ext = path.extension(filePath).toLowerCase();
      
      List<String> allExtensions = [
        ...AppConstants.imageExtensions,
        ...AppConstants.videoExtensions,
        ...AppConstants.audioExtensions,
        ...AppConstants.documentExtensions,
      ];
      
      return allExtensions.contains(ext);
    } catch (e) {
      return false;
    }
  }

  bool _isRecentlyModified(DateTime modifiedDate) {
    // Consider files modified in the last 30 days as potentially recoverable
    DateTime thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    return modifiedDate.isAfter(thirtyDaysAgo);
  }

  FileType _getFileType(String filePath) {
    final ext = path.extension(filePath).toLowerCase();
    
    if (AppConstants.imageExtensions.contains(ext)) {
      return FileType.image;
    } else if (AppConstants.videoExtensions.contains(ext)) {
      return FileType.video;
    } else if (AppConstants.audioExtensions.contains(ext)) {
      return FileType.audio;
    } else if (AppConstants.documentExtensions.contains(ext)) {
      return FileType.document;
    } else {
      return FileType.other;
    }
  }

  void _printDebug(String message) {
    print('[LocalDatasource] $message');
  }

  Future<bool> recoverFile(RecoveryFileEntity file, String destinationPath) async {
    try {
      File sourceFile = File(file.path);
      File destinationFile = File(destinationPath);
      
      await destinationFile.parent.create(recursive: true);
      await sourceFile.copy(destinationFile.absolute.path);
      
      return true;
    } catch (e) {
      print('Error recovering file: $e');
      return false;
    }
  }

  Future<bool> recoverFiles(List<RecoveryFileEntity> files, String destinationDir) async {
    try {
      for (var file in files) {
        String destinationPath = '$destinationDir/${file.name}';
        bool success = await recoverFile(file, destinationPath);
        if (!success) {
          return false;
        }
      }
      return true;
    } catch (e) {
      print('Error recovering files: $e');
      return false;
    }
  }

  Future<List<RecoveryFileEntity>> getRecoveredFiles() async {
    // Implementation to get previously recovered files
    return [];
  }
}
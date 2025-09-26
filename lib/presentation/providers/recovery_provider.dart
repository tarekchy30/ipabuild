import 'package:data_recovery_app/data/re/recovery_repository.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:data_recovery_app/data/datasources/local_datasource.dart';
import 'package:flutter/foundation.dart';
import 'package:data_recovery_app/domain/entities/recovery_file_entity.dart';
import 'package:data_recovery_app/services/recovery/recovery_service.dart';
import 'package:data_recovery_app/core/utils/permission_utils.dart';

class RecoveryProvider with ChangeNotifier {
  final RecoveryService _recoveryService;
  
  List<RecoveryFileEntity> _recoveredFiles = [];
  List<RecoveryFileEntity> _selectedFiles = [];
  bool _isScanning = false;
  bool _isRecovering = false;
  double _scanProgress = 0.0;
  double _recoveryProgress = 0.0;
  String _currentStatus = 'Ready to scan';
  bool _hasPermissions = false;
  bool _permissionRequested = false;
  FileType _currentFilter = FileType.other;

  RecoveryProvider({RecoveryService? recoveryService})
      : _recoveryService = recoveryService ?? RecoveryService(
          repository: RecoveryRepository(
            localDatasource: LocalDatasource(),
          ),
        );

  // Getters
  List<RecoveryFileEntity> get recoveredFiles {
    if (_currentFilter == FileType.other) {
      return _recoveredFiles;
    }
    return _recoveredFiles.where((file) => file.type == _currentFilter).toList();
  }
  
  List<RecoveryFileEntity> get selectedFiles => _selectedFiles;
  bool get isScanning => _isScanning;
  bool get isRecovering => _isRecovering;
  double get scanProgress => _scanProgress;
  double get recoveryProgress => _recoveryProgress;
  String get currentStatus => _currentStatus;
  bool get hasPermissions => _hasPermissions;
  bool get permissionRequested => _permissionRequested;
  FileType get currentFilter => _currentFilter;

  // ADD THE MISSING METHOD HERE
  List<RecoveryFileEntity> getFilesByType(FileType fileType) {
    return _recoveredFiles.where((file) => file.type == fileType).toList();
  }

  // File category methods
  int getFileCountByType(FileType fileType) {
    return _recoveredFiles.where((file) => file.type == fileType).length;
  }

  List<RecoveryFileEntity> getSampleFilesByType(FileType fileType) {
    final files = _recoveredFiles.where((file) => file.type == fileType).toList();
    return files.take(4).toList();
  }

  // Filter methods
  void setFilter(FileType fileType) {
    _currentFilter = fileType;
    notifyListeners();
  }

  Future<void> checkPermissions() async {
    try {
      _hasPermissions = await PermissionUtils.hasRequiredPermissions();
      _currentStatus = _hasPermissions 
          ? 'Permissions granted. Ready to scan.' 
          : 'Storage permissions required.';
      notifyListeners();
    } catch (e) {
      _currentStatus = 'Error checking permissions: $e';
      notifyListeners();
    }
  }

  Future<void> requestPermissions() async {
    try {
      _permissionRequested = true;
      _currentStatus = 'Requesting permissions...';
      notifyListeners();

      final results = await [
        Permission.storage,
        Permission.manageExternalStorage,
      ].request();
      
      _hasPermissions = await PermissionUtils.hasRequiredPermissions();
      
      if (_hasPermissions) {
        _currentStatus = 'Permissions granted! You can now start scanning.';
      } else {
        _currentStatus = 'Permissions denied. Some features may not work.';
        
        final storageStatus = results[Permission.storage];
        final manageStorageStatus = results[Permission.manageExternalStorage];
        
        if (storageStatus != null && !storageStatus.isGranted) {
          _currentStatus += '\nStorage permission denied.';
        }
        if (manageStorageStatus != null && !manageStorageStatus.isGranted) {
          _currentStatus += '\nManage storage permission denied.';
        }
        
        _currentStatus += '\n\nPlease grant permissions in app settings.';
      }
      
      notifyListeners();
    } catch (e) {
      _currentStatus = 'Error requesting permissions: $e';
      notifyListeners();
    }
  }

  Future<void> openAppSettings() async {
    await openAppSettings();
  }

  void _updateScanProgress(double progress, String status) {
    _scanProgress = progress;
    _currentStatus = status;
    notifyListeners();
  }

  Future<void> startScan() async {
    if (!_hasPermissions) {
      _currentStatus = 'Please grant storage permissions first.';
      notifyListeners();
      
      if (!_permissionRequested) {
        await requestPermissions();
      }
      return;
    }

    _isScanning = true;
    _scanProgress = 0.0;
    _currentStatus = 'Starting deep scan...';
    _recoveredFiles.clear();
    _selectedFiles.clear();
    _currentFilter = FileType.other;
    notifyListeners();

    try {
      _updateScanProgress(0.1, 'Scanning internal storage...');
      await Future.delayed(const Duration(milliseconds: 500));
      
      _updateScanProgress(0.3, 'Scanning Downloads folder...');
      await Future.delayed(const Duration(milliseconds: 500));
      
      _updateScanProgress(0.5, 'Scanning media folders...');
      await Future.delayed(const Duration(milliseconds: 500));
      
      _updateScanProgress(0.7, 'Scanning documents...');
      await Future.delayed(const Duration(milliseconds: 500));
      
      _updateScanProgress(0.9, 'Analyzing found files...');
      await Future.delayed(const Duration(milliseconds: 500));

      List<RecoveryFileEntity> files = await _recoveryService.scanDeletedFiles();
      _recoveredFiles = files;
      
      _updateScanProgress(1.0, 'Scan completed!');
      _currentStatus = 'Deep scan completed. Found ${_recoveredFiles.length} potentially recoverable files.';
    } catch (e) {
      _currentStatus = 'Scan failed: $e';
      _isScanning = false;
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  void toggleFileSelection(RecoveryFileEntity file) {
    final index = _recoveredFiles.indexWhere((f) => f.path == file.path);
    if (index != -1) {
      _recoveredFiles[index].isSelected = !_recoveredFiles[index].isSelected;
      
      if (_recoveredFiles[index].isSelected) {
        _selectedFiles.add(_recoveredFiles[index]);
      } else {
        _selectedFiles.removeWhere((f) => f.path == file.path);
      }
      notifyListeners();
    }
  }

  void selectAllFiles() {
    for (var file in _recoveredFiles) {
      file.isSelected = true;
    }
    _selectedFiles = List.from(_recoveredFiles);
    notifyListeners();
  }

  void clearSelection() {
    for (var file in _recoveredFiles) {
      file.isSelected = false;
    }
    _selectedFiles.clear();
    notifyListeners();
  }

  Future<bool> recoverSelectedFiles(String destinationDir) async {
    if (_selectedFiles.isEmpty) return false;
    
    _isRecovering = true;
    _recoveryProgress = 0.0;
    _currentStatus = 'Starting recovery...';
    notifyListeners();

    try {
      bool success = await _recoveryService.recoverFiles(_selectedFiles, destinationDir);
      _recoveryProgress = 1.0;
      _currentStatus = success ? 
          'Recovery completed successfully!' : 
          'Recovery failed for some files.';
      
      if (success) {
        clearSelection();
      }
      
      return success;
    } catch (e) {
      _currentStatus = 'Recovery error: $e';
      return false;
    } finally {
      _isRecovering = false;
      notifyListeners();
    }
  }

  // File type detection method
  FileType _getFileType(String extension) {
    final ext = extension.toLowerCase();
    
    final imageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp', 'heic'];
    final videoExtensions = ['mp4', 'avi', 'mov', 'mkv', 'flv', 'wmv', '3gp', 'm4v'];
    final audioExtensions = ['mp3', 'wav', 'aac', 'flac', 'm4a', 'ogg'];
    final documentExtensions = ['pdf', 'doc', 'docx', 'txt', 'xls', 'xlsx', 'ppt', 'pptx'];
    
    if (imageExtensions.contains(ext)) return FileType.image;
    if (videoExtensions.contains(ext)) return FileType.video;
    if (audioExtensions.contains(ext)) return FileType.audio;
    if (documentExtensions.contains(ext)) return FileType.document;
    
    return FileType.other;
  }

  // Method to update file types after scan
  void updateFileTypes() {
    for (var file in _recoveredFiles) {
      // You need to determine how to get the file extension from your file entity
      // file.type = _getFileType(file.extension);
    }
    notifyListeners();
  }
}
import 'package:permission_handler/permission_handler.dart';

class PermissionUtils {
  static Future<bool> requestStoragePermission() async {
    var status = await Permission.storage.status;
    
    if (status.isGranted) {
      return true;
    } else {
      status = await Permission.storage.request();
      return status.isGranted;
    }
  }

  static Future<bool> requestManageExternalStorage() async {
    var status = await Permission.manageExternalStorage.status;
    
    if (status.isGranted) {
      return true;
    } else {
      status = await Permission.manageExternalStorage.request();
      return status.isGranted;
    }
  }

  static Future<bool> hasRequiredPermissions() async {
    final storageGranted = await Permission.storage.isGranted;
    final manageStorageGranted = await Permission.manageExternalStorage.isGranted;
    
    return storageGranted && manageStorageGranted;
  }
}
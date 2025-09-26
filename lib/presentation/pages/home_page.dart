import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:data_recovery_app/domain/entities/recovery_file_entity.dart';
import 'package:data_recovery_app/presentation/pages/file_preview_page.dart';
import 'package:data_recovery_app/presentation/pages/recovery_results_page.dart';
import 'package:data_recovery_app/presentation/pages/settings_page.dart';
import 'package:data_recovery_app/presentation/providers/recovery_provider.dart';
import 'package:data_recovery_app/presentation/widgets/file_category_card.dart';
import 'package:data_recovery_app/presentation/widgets/file_list_tile.dart';
import 'package:data_recovery_app/presentation/widgets/empty_state.dart';
import 'package:data_recovery_app/presentation/widgets/progress_indicator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  bool _isCheckingPermissions = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<Color?> _backgroundColorAnimation;

  // Modern gradient colors
  final Color _primaryColor = const Color(0xFF6366F1); // Modern indigo
  final Color _secondaryColor = const Color(0xFF8B5CF6); // Modern purple
  final Color _accentColor = const Color(0xFF06B6D4); // Modern cyan

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );
    
    _backgroundColorAnimation = ColorTween(
      begin: Colors.grey[50],
      end: const Color(0xFFF8FAFC),
    ).animate(_animationController);
    
    _animationController.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAndRequestPermissions());
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _checkAndRequestPermissions() async {
    setState(() => _isCheckingPermissions = true);
    final provider = Provider.of<RecoveryProvider>(context, listen: false);
    await provider.checkPermissions();
    if (!provider.hasPermissions) await _requestPermissions();
    setState(() => _isCheckingPermissions = false);
  }

  Future<void> _requestPermissions() async {
    try {
      PermissionStatus status;
      
      if (Platform.isAndroid) {
        // Android: Request manage external storage permission
        status = await Permission.manageExternalStorage.request();
      } else if (Platform.isIOS) {
        // iOS: Request photos permission (limited access)
        status = await Permission.photos.request();
      } else {
        // Other platforms - use a basic storage permission
        status = await Permission.storage.request();
      }

      if (status.isGranted) {
        final provider = Provider.of<RecoveryProvider>(context, listen: false);
        await provider.checkPermissions();
      } else if (status.isPermanentlyDenied) {
        _showPermissionDeniedDialog(Platform.isIOS);
      }
    } catch (e) {
      print('Error requesting permissions: $e');
    }
  }

  void _showPermissionDeniedDialog(bool isIOS) {
    String message;
    String title;
    
    if (isIOS) {
      title = 'Photo Library Access Required';
      message = 'Photo library access is required to scan for recoverable media files. '
          'Please enable it in Settings to use data recovery features.';
    } else {
      title = 'Storage Permission Required';
      message = 'Storage permission is permanently denied. Please enable it in app settings '
          'to use data recovery features.';
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange, Colors.orange[300]!],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_amber_rounded, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Text(title, 
                 style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[800])),
          ],
        ),
        content: Text(
          message,
          style: TextStyle(color: Colors.grey[600]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[600])),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_primaryColor, _secondaryColor],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                openAppSettings();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Open Settings', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  // Platform-aware recovery path
  Future<String> _getRecoveryPath() async {
    if (Platform.isAndroid) {
      return '/storage/emulated/0/Download/RecoveredFiles';
    } else if (Platform.isIOS) {
      final directory = await getApplicationDocumentsDirectory();
      return '${directory.path}/RecoveredFiles';
    }
    return (await getDownloadsDirectory())?.path ?? '';
  }

  void _navigateToRecoveryResults(BuildContext context) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => RecoveryResultsPage(
          primaryColor: _primaryColor,
          secondaryColor: _secondaryColor,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  void _navigateToSettings(BuildContext context) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => SettingsPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) => SlideTransition(
          position: Tween<Offset>(begin: const Offset(1.0, 0.0), end: Offset.zero).animate(animation),
          child: child,
        ),
      ),
    );
  }

  void _navigateToFilePreview(BuildContext context, RecoveryFileEntity file) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => FilePreviewPage(file: file),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            ScaleTransition(scale: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _backgroundColorAnimation,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: _backgroundColorAnimation.value,
          appBar: AppBar(
            title: Text(
              Platform.isIOS ? 'File Recovery (iOS)' : 'Data Recovery',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
            ),
            backgroundColor: _primaryColor,
            elevation: 0,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24))
            ),
            actions: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.white.withOpacity(0.2), Colors.white.withOpacity(0.1)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.settings, color: Colors.white),
                  onPressed: () => _navigateToSettings(context),
                ),
              ),
            ],
          ),
          body: _isCheckingPermissions
              ? _buildLoadingScreen()
              : ScaleTransition(
                  scale: _scaleAnimation,
                  child: DefaultTabController(
                    length: 2,
                    child: Column(
                      children: [
                        // Modern Tab Bar
                        Container(
                          margin: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.white, Colors.grey[50]!],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 20,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TabBar(
                            labelColor: _primaryColor,
                            unselectedLabelColor: Colors.grey[600],
                            indicatorSize: TabBarIndicatorSize.tab,
                            indicator: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [_primaryColor, _secondaryColor],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: _primaryColor.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                            tabs: const [
                              Tab(
                                icon: Icon(Icons.dashboard_rounded, size: 20),
                                text: 'Overview',
                              ),
                              Tab(
                                icon: Icon(Icons.folder_rounded, size: 20),
                                text: 'Files',
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: TabBarView(
                            children: [
                              OverviewTab(
                                onViewResults: () => _navigateToRecoveryResults(context),
                                onRequestPermissions: _requestPermissions,
                                primaryColor: _primaryColor,
                                secondaryColor: _secondaryColor,
                                accentColor: _accentColor,
                              ),
                              FilesTab(
                                onFilePreview: (file) => _navigateToFilePreview(context, file),
                                primaryColor: _primaryColor,
                                secondaryColor: _secondaryColor,
                                onRecoverFiles: _startRecoveryProcess,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          floatingActionButton: Consumer<RecoveryProvider>(
            builder: (context, provider, child) => AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              child: FloatingActionButton(
                onPressed: !provider.hasPermissions
                    ? () => _requestPermissions()
                    : provider.isScanning
                        ? null
                        : () => provider.startScan(),
                backgroundColor: !provider.hasPermissions ? Colors.orange : _primaryColor,
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: !provider.hasPermissions
                      ? const Icon(Icons.lock_open, key: ValueKey('lock'), color: Colors.white)
                      : provider.isScanning
                          ? CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation(Colors.white), 
                              strokeWidth: 3, 
                              key: const ValueKey('loading'))
                          : Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [_secondaryColor, _accentColor],
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.search_rounded, key: ValueKey('search'), color: Colors.white),
                            ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingScreen() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_primaryColor, _secondaryColor],
                ),
                shape: BoxShape.circle,
              ),
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(Colors.white),
                strokeWidth: 3,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              Platform.isIOS ? 'Checking Photo Access...' : 'Checking Permissions...',
              style: const TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );

  // Updated recovery process with platform awareness
  void _startRecoveryProcess(BuildContext context, RecoveryProvider provider) async {
    try {
      final recoveryPath = await _getRecoveryPath();
      final success = await provider.recoverSelectedFiles(recoveryPath);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(success ? 'Files recovered successfully!' : 'Some files failed to recover'),
          backgroundColor: success ? Colors.green : Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Recovery failed: ${e.toString()}'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      }
    }
  }
}

// Update FilesTab to accept onRecoverFiles callback
class FilesTab extends StatelessWidget {
  final Function(RecoveryFileEntity) onFilePreview;
  final Color primaryColor;
  final Color secondaryColor;
  final Function(BuildContext, RecoveryProvider) onRecoverFiles;

  const FilesTab({
    super.key, 
    required this.onFilePreview,
    required this.primaryColor,
    required this.secondaryColor,
    required this.onRecoverFiles,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecoveryProvider>(context);

    if (provider.recoveredFiles.isEmpty) {
      return EmptyState(
        icon: Icons.folder_open, 
        title: 'No files found', 
        description: Platform.isIOS 
            ? 'Start a scan to find accessible media files'
            : 'Start a scan to find recoverable files',
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
      );
    }

    return Column(
      children: [
        if (provider.selectedFiles.isNotEmpty) _buildSelectionBar(context, provider),
        _buildFilterButtons(provider),
        Expanded(
          child: ListView.builder(
            itemCount: provider.recoveredFiles.length,
            itemBuilder: (context, index) {
              final file = provider.recoveredFiles[index];
              return FileListTile(
                file: file, 
                onTap: () => onFilePreview(file), 
                onSelected: (selected) {
                  provider.toggleFileSelection(file);
                },
                primaryColor: primaryColor,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSelectionBar(BuildContext context, RecoveryProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor.withOpacity(0.1), secondaryColor.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [primaryColor, secondaryColor]),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.info_outline, size: 16, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${provider.selectedFiles.length} files selected',
              style: TextStyle(color: primaryColor, fontWeight: FontWeight.w600),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [primaryColor, secondaryColor]),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () => _showRecoveryDialog(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text('Recover Selected', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  void _showRecoveryDialog(BuildContext context) {
    final provider = Provider.of<RecoveryProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, Colors.grey[50]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [primaryColor, secondaryColor]),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.folder_rounded, size: 20, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Text('Recover Files', 
                         style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey[800])),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Recover ${provider.selectedFiles.length} selected files to:',
                    style: TextStyle(color: Colors.grey[700])),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: FutureBuilder<String>(
                    future: _getPlatformRecoveryPath(),
                    builder: (context, snapshot) {
                      final path = snapshot.data ?? 'App Documents/RecoveredFiles';
                      return Text(path,
                          style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor));
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  Platform.isIOS 
                      ? 'Files will be saved to your app documents folder.'
                      : 'This may take a few minutes depending on file sizes.',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel', style: TextStyle(color: Colors.grey[600])),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [primaryColor, secondaryColor]),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: primaryColor.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          onRecoverFiles(context, provider);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text('Start Recovery', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<String> _getPlatformRecoveryPath() async {
    if (Platform.isAndroid) {
      return '/Downloads/RecoveredFiles/';
    } else if (Platform.isIOS) {
      final directory = await getApplicationDocumentsDirectory();
      return '${directory.path}/RecoveredFiles/';
    }
    return 'RecoveredFiles/';
  }

  // ... rest of your FilesTab methods (buildFilterButtons, buildFilterChip) remain the same
  Widget _buildFilterButtons(RecoveryProvider provider) {
    return Container(
      height: 60,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildFilterChip('All Files', FileType.other, provider),
          _buildFilterChip('Images', FileType.image, provider),
          _buildFilterChip('Videos', FileType.video, provider),
          _buildFilterChip('Audio', FileType.audio, provider),
          _buildFilterChip('Documents', FileType.document, provider),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, FileType fileType, RecoveryProvider provider) {
    final isSelected = provider.currentFilter == fileType;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: isSelected ? BoxDecoration(
        gradient: LinearGradient(colors: [primaryColor, secondaryColor]),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ) : null,
      child: FilterChip(
        label: Text(label, style: TextStyle(
          color: isSelected ? Colors.white : Colors.grey[700],
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        )),
        selected: isSelected,
        onSelected: (selected) => provider.setFilter(selected ? fileType : FileType.other),
        backgroundColor: isSelected ? null : Colors.grey[100],
        selectedColor: Colors.transparent,
        checkmarkColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? Colors.transparent : Colors.grey[300]!,
          ),
        ),
      ),
    );
  }
}

// ... rest of your OverviewTab class remains the same
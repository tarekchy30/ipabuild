import 'package:flutter/material.dart';
import 'package:data_recovery_app/domain/entities/recovery_file_entity.dart';
import 'package:provider/provider.dart';
import 'package:data_recovery_app/presentation/providers/recovery_provider.dart';
import 'dart:io';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';

class FileCategoryCard extends StatelessWidget {
  final FileType fileType;
  final int count;
  final Color primaryColor;
  final Color secondaryColor;

  const FileCategoryCard({
    super.key,
    required this.fileType,
    required this.count, 
    required this.primaryColor, 
    required this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecoveryProvider>(context);
    final sampleFiles = provider.getSampleFilesByType(fileType);
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      decoration: BoxDecoration(
        gradient: _getCardGradient(),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _getCardColor().withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            // Add navigation to filtered results
            provider.setFilter(fileType);
          },
          splashColor: Colors.white.withOpacity(0.2),
          highlightColor: Colors.white.withOpacity(0.1),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Show actual thumbnails for images and videos
                if (fileType == FileType.image || fileType == FileType.video)
                  _buildThumbnailPreview(sampleFiles, fileType)
                else
                  _buildDefaultIcon(fileType),
                
                const SizedBox(height: 12),
                Text(
                  _getFileTypeName(fileType),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$count ${count == 1 ? 'file' : 'files'}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getFileTypeName(FileType type) {
    switch (type) {
      case FileType.image: return 'Images';
      case FileType.video: return 'Videos';
      case FileType.audio: return 'Audio';
      case FileType.document: return 'Documents';
      default: return 'Other Files';
    }
  }

  Widget _buildThumbnailPreview(List<RecoveryFileEntity> sampleFiles, FileType fileType) {
    if (sampleFiles.isEmpty) {
      return _buildDefaultIcon(fileType);
    }

    final filesToShow = sampleFiles.take(4).toList();
    
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: GridView.count(
          crossAxisCount: filesToShow.length > 1 ? 2 : 1,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
          children: filesToShow.map((file) => _buildThumbnailItem(file)).toList(),
        ),
      ),
    );
  }

  Widget _buildThumbnailItem(RecoveryFileEntity file) {
    return FutureBuilder<bool>(
      future: _checkFileExists(file.path),
      builder: (context, snapshot) {
        final fileExists = snapshot.data ?? false;
        
        if (!fileExists) {
          return _buildPlaceholderIcon(file.type);
        }

        if (file.type == FileType.image) {
          return Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: FileImage(File(file.path)),
                fit: BoxFit.cover,
                onError: (exception, stackTrace) {
                  // Fallback to placeholder if image fails to load
                },
              ),
            ),
          );
        } else if (file.type == FileType.video) {
          return FutureBuilder<String?>(
            future: _getVideoThumbnail(file.path),
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data != null) {
                return Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: FileImage(File(snapshot.data!)),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                );
              }
              
              return _buildPlaceholderIcon(file.type);
            },
          );
        }
        
        return _buildPlaceholderIcon(file.type);
      },
    );
  }

  Future<String?> _getVideoThumbnail(String videoPath) async {
    try {
      debugPrint("Generating thumbnail for: $videoPath");
      final thumb = await VideoThumbnail.thumbnailFile(
        video: videoPath,
        thumbnailPath: (await getTemporaryDirectory()).path,
        imageFormat: ImageFormat.JPEG,
        maxHeight: 100,
        quality: 25,
      );
      debugPrint("Thumbnail generated: $thumb");
      return thumb;
    } catch (e) {
      debugPrint("Thumbnail error: $e");
      return null;
    }
  }

  Widget _buildDefaultIcon(FileType fileType) {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
      ),
      child: Center(
        child: Icon(
          _getFileIcon(fileType),
          color: Colors.white,
          size: 32,
        ),
      ),
    );
  }

  Widget _buildPlaceholderIcon(FileType fileType) {
    return Container(
      color: Colors.white.withOpacity(0.1),
      child: Center(
        child: Icon(
          _getFileIcon(fileType),
          color: Colors.white.withOpacity(0.7),
          size: 20,
        ),
      ),
    );
  }

  IconData _getFileIcon(FileType fileType) {
    switch (fileType) {
      case FileType.image: return Icons.photo_rounded;
      case FileType.video: return Icons.videocam_rounded;
      case FileType.audio: return Icons.audiotrack_rounded;
      case FileType.document: return Icons.description_rounded;
      default: return Icons.insert_drive_file_rounded;
    }
  }

  LinearGradient _getCardGradient() {
    // Use the provided gradient colors with variations based on file type
    switch (fileType) {
      case FileType.image:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryColor, _adjustColor(primaryColor, -0.2)],
        );
      case FileType.video:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [secondaryColor, _adjustColor(secondaryColor, -0.2)],
        );
      case FileType.audio:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_adjustColor(primaryColor, 0.3), _adjustColor(secondaryColor, 0.3)],
        );
      case FileType.document:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_adjustColor(secondaryColor, 0.2), _adjustColor(primaryColor, 0.2)],
        );
      default:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.grey[600]!, Colors.grey[800]!],
        );
    }
  }

  Color _adjustColor(Color baseColor, double amount) {
    final hsl = HSLColor.fromColor(baseColor);
    final lightness = (hsl.lightness + amount).clamp(0.0, 1.0);
    return hsl.withLightness(lightness).toColor();
  }

  Color _getCardColor() {
    switch (fileType) {
      case FileType.image: return primaryColor;
      case FileType.video: return secondaryColor;
      case FileType.audio: return _adjustColor(primaryColor, 0.3);
      case FileType.document: return _adjustColor(secondaryColor, 0.2);
      default: return Colors.grey;
    }
  }

  Future<bool> _checkFileExists(String path) async {
    try {
      final file = File(path);
      final exists = await file.exists();
      debugPrint("Checking file: $path → Exists: $exists");
      return exists;
    } catch (e) {
      debugPrint("File check error: $e");
      return false;
    }
  }
}

class OverviewTab extends StatelessWidget {
  final VoidCallback onViewResults;
  final VoidCallback onRequestPermissions;
  final Color primaryColor;
  final Color secondaryColor;
  final Color accentColor;

  const OverviewTab({
    super.key,
    required this.onViewResults,
    required this.onRequestPermissions,
    required this.primaryColor,
    required this.secondaryColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecoveryProvider>(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!provider.hasPermissions) 
            _buildPermissionCard(),
          
          _buildStatusCard(context, provider),
          
          const SizedBox(height: 24),
          Text('File Categories',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.grey[800])),
          const SizedBox(height: 16),
          
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              FileCategoryCard(
                fileType: FileType.image, 
                count: provider.getFileCountByType(FileType.image),
                primaryColor: primaryColor,
                secondaryColor: secondaryColor,
              ),
              FileCategoryCard(
                fileType: FileType.video, 
                count: provider.getFileCountByType(FileType.video),
                primaryColor: primaryColor,
                secondaryColor: secondaryColor,
              ),
              FileCategoryCard(
                fileType: FileType.audio, 
                count: provider.getFileCountByType(FileType.audio),
                primaryColor: primaryColor,
                secondaryColor: secondaryColor,
              ),
              FileCategoryCard(
                fileType: FileType.document, 
                count: provider.getFileCountByType(FileType.document),
                primaryColor: primaryColor,
                secondaryColor: secondaryColor,
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          Text('Quick Actions',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.grey[800])),
          const SizedBox(height: 16),
          
          _buildActionButtons(context, provider),
        ],
      ),
    );
  }

  Widget _buildPermissionCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange[100]!, Colors.orange[50]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange, Colors.orange[300]!],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_amber_rounded, size: 32, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text('Storage Permission Required',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange[800])),
            const SizedBox(height: 8),
            Text('Grant storage permissions to start scanning for recoverable files',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.orange[700])),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange, Colors.orange[400]!],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: onRequestPermissions,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                ),
                child: Text('Grant Permissions', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, RecoveryProvider provider) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, Colors.grey[50]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryColor, secondaryColor],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.analytics_rounded, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Text('Scan Status',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800])),
              ],
            ),
            const SizedBox(height: 16),
            Text(provider.currentStatus, 
                 style: TextStyle(fontSize: 14, color: Colors.grey[600])),
            if (provider.isScanning) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: provider.scanProgress,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                borderRadius: BorderRadius.circular(10),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, RecoveryProvider provider) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                icon: Icons.select_all_rounded,
                label: 'Select All',
                onPressed: provider.recoveredFiles.isEmpty ? null : () {
                  Provider.of<RecoveryProvider>(context, listen: false).selectAllFiles();
                },
                gradient: LinearGradient(colors: [Colors.green, Colors.green[400]!]),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                icon: Icons.clear_all_rounded,
                label: 'Clear',
                onPressed: provider.selectedFiles.isEmpty ? null : () {
                  Provider.of<RecoveryProvider>(context, listen: false).clearSelection();
                },
                gradient: LinearGradient(colors: [Colors.orange, Colors.orange[400]!]),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildActionButton(
          icon: Icons.list_alt_rounded,
          label: 'View Detailed Results',
          onPressed: provider.recoveredFiles.isEmpty ? null : onViewResults,
          gradient: LinearGradient(colors: [primaryColor, secondaryColor]),
          isFullWidth: true,
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    required Gradient gradient,
    bool isFullWidth = false,
  }) {
    return Container(
      width: isFullWidth ? double.infinity : null,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (gradient.colors.first as Color).withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: Colors.white),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label, 
                style: TextStyle(fontWeight: FontWeight.w500, color: Colors.white),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
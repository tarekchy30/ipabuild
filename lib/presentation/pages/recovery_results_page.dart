import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:data_recovery_app/presentation/providers/recovery_provider.dart';
import 'package:data_recovery_app/domain/entities/recovery_file_entity.dart';
import 'package:data_recovery_app/presentation/widgets/file_list_tile.dart';
import 'package:data_recovery_app/presentation/widgets/empty_state.dart';

class RecoveryResultsPage extends StatelessWidget {
  final FileType? filterType;
  final Color primaryColor;
  final Color secondaryColor;

  const RecoveryResultsPage({
    super.key, 
    this.filterType,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(filterType != null ? '${_getFileTypeName(filterType!)} Results' : 'All Results'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<RecoveryProvider>(
        builder: (context, provider, child) {
          final files = filterType != null 
              ? provider.getFilesByType(filterType!)
              : provider.recoveredFiles;

          if (files.isEmpty) {
            return EmptyState(
              icon: Icons.search_off,
              title: 'No files found',
              description: filterType != null
                  ? 'No ${_getFileTypeName(filterType!).toLowerCase()} files recovered yet'
                  : 'No files recovered yet. Start a scan first.',
              primaryColor: primaryColor,
              secondaryColor: secondaryColor,
            );
          }

          return Column(
            children: [
              // Summary Card
              Container(
                margin: const EdgeInsets.all(16),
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
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [primaryColor, secondaryColor],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.folder, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recovery Summary',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[800],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${files.length} files • ${_calculateTotalSize(files)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [primaryColor, secondaryColor],
                          ),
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
                          onPressed: () => _exportResults(context, files),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text('Export List', style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Filter Chips
              Container(
                height: 70,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Filter by type:',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildFilterChip(context, null, 'All', provider.recoveredFiles.length),
                          _buildFilterChip(context, FileType.image, 'Images', 
                              provider.getFileCountByType(FileType.image)),
                          _buildFilterChip(context, FileType.video, 'Videos', 
                              provider.getFileCountByType(FileType.video)),
                          _buildFilterChip(context, FileType.audio, 'Audio', 
                              provider.getFileCountByType(FileType.audio)),
                          _buildFilterChip(context, FileType.document, 'Documents', 
                              provider.getFileCountByType(FileType.document)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Files List
              Expanded(
                child: ListView.builder(
                  itemCount: files.length,
                  itemBuilder: (context, index) {
                    final file = files[index];
                    return FileListTile(
                      file: file,
                      onTap: () {
                        // Handle file preview if needed
                        // You can navigate to file preview page here
                      },
                      onSelected: (selected) {
                        Provider.of<RecoveryProvider>(context, listen: false)
                            .toggleFileSelection(file);
                      },
                      primaryColor: primaryColor,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: Consumer<RecoveryProvider>(
        builder: (context, provider, child) {
          if (provider.selectedFiles.isEmpty) return const SizedBox.shrink();
          
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green, Colors.green[700]!],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FloatingActionButton.extended(
              onPressed: () => _recoverSelectedFiles(context),
              icon: const Icon(Icons.download, color: Colors.white),
              label: Text(
                'Recover ${provider.selectedFiles.length}',
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
          );
        },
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

  Widget _buildFilterChip(BuildContext context, FileType? type, String label, int count) {
    final isSelected = filterType == type;
    
    return Container(
      margin: const EdgeInsets.only(right: 8),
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
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => RecoveryResultsPage(
                  filterType: type,
                  primaryColor: primaryColor,
                  secondaryColor: secondaryColor,
                ),
              ),
            );
          }
        },
        label: Text(
          '$label ($count)',
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[700],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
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

  String _calculateTotalSize(List<RecoveryFileEntity> files) {
    final totalSize = files.fold<int>(0, (sum, file) => sum + file.size);
    
    if (totalSize < 1024) return '$totalSize B';
    if (totalSize < 1048576) return '${(totalSize / 1024).toStringAsFixed(1)} KB';
    if (totalSize < 1073741824) return '${(totalSize / 1048576).toStringAsFixed(1)} MB';
    return '${(totalSize / 1073741824).toStringAsFixed(1)} GB';
  }

  void _exportResults(BuildContext context, List<RecoveryFileEntity> files) async {
    try {
      // Simple export to a text file
      final StringBuffer content = StringBuffer();
      content.writeln('Data Recovery Results - ${DateTime.now()}');
      content.writeln('=' * 50);
      content.writeln();
      
      for (var file in files) {
        content.writeln('Name: ${file.name}');
        content.writeln('Size: ${file.formattedSize}');
        content.writeln('Type: ${file.type.name}');
        content.writeln('Path: ${file.path}');
        content.writeln('Modified: ${file.modifiedDate}');
        content.writeln('-' * 30);
      }

      // In a real app, you'd save this to a file and share it
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Exported files to recovery list'),
          backgroundColor: primaryColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Export failed: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _recoverSelectedFiles(BuildContext context) {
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
                      child: const Icon(Icons.download_rounded, size: 20, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Recover Files', 
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey[800]),
                    ),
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
                  child: Text(
                    '/Downloads/RecoveredFiles/',
                    style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor),
                  ),
                ),
                const SizedBox(height: 16),
                Text('This may take a few minutes depending on file sizes.',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12)),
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
                          _startRecoveryProcess(context, provider);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('Start Recovery', style: TextStyle(color: Colors.white)),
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

  void _startRecoveryProcess(BuildContext context, RecoveryProvider provider) async {
    final freshContext = context;
    
    try {
      final success = await provider.recoverSelectedFiles(
        '/storage/emulated/0/Download/RecoveredFiles',
      );
      
      if (freshContext.mounted) {
        if (success) {
          ScaffoldMessenger.of(freshContext).showSnackBar(
            SnackBar(
              content: const Text('Files recovered successfully!'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        } else {
          ScaffoldMessenger.of(freshContext).showSnackBar(
            SnackBar(
              content: const Text('Some files failed to recover'),
              backgroundColor: Colors.orange,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      }
    } catch (e) {
      if (freshContext.mounted) {
        ScaffoldMessenger.of(freshContext).showSnackBar(
          SnackBar(
            content: Text('Recovery failed: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }
}
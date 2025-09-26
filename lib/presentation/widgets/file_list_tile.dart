import 'package:flutter/material.dart';
import 'package:data_recovery_app/domain/entities/recovery_file_entity.dart';
import 'dart:io';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';

class FileListTile extends StatefulWidget {
  final RecoveryFileEntity file;
  final VoidCallback? onTap;
  final ValueChanged<bool?>? onSelected;

  const FileListTile({
    Key? key,
    required this.file,
    this.onTap,
    this.onSelected, required Color primaryColor,
  }) : super(key: key);

  @override
  _FileListTileState createState() => _FileListTileState();
}

class _FileListTileState extends State<FileListTile> {
  String? _videoThumbnailPath;
  bool _isLoadingThumbnail = false;

  @override
  void initState() {
    super.initState();
    if (widget.file.type == FileType.video) {
      _generateVideoThumbnail();
    }
  }

  Future<void> _generateVideoThumbnail() async {
    if (_isLoadingThumbnail) return;
    
    setState(() {
      _isLoadingThumbnail = true;
    });

    try {
      final thumbnailPath = await VideoThumbnail.thumbnailFile(
        video: widget.file.path,
        thumbnailPath: (await getTemporaryDirectory()).path,
        imageFormat: ImageFormat.JPEG,
        maxHeight: 150,
        quality: 50,
      );
      
      if (mounted) {
        setState(() {
          _videoThumbnailPath = thumbnailPath;
          _isLoadingThumbnail = false;
        });
      }
    } catch (e) {
      print('Error generating thumbnail for ${widget.file.name}: $e');
      if (mounted) {
        setState(() {
          _isLoadingThumbnail = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 200),
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
        border: widget.file.isSelected 
            ? Border.all(color: Colors.blue, width: 2)
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: widget.onTap,
          splashColor: Colors.blue.withOpacity(0.1),
          highlightColor: Colors.blue.withOpacity(0.05),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildThumbnail(),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.file.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: Colors.grey[800],
                        ),
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getFileColor().withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              widget.file.extension.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: _getFileColor(),
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Text(
                            widget.file.formattedSize,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Modified: ${_formatDate(widget.file.modifiedDate)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                Transform.scale(
                  scale: 1.3,
                  child: Checkbox(
                    value: widget.file.isSelected,
                    onChanged: widget.onSelected,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    fillColor: MaterialStateProperty.resolveWith<Color>((states) {
                      if (states.contains(MaterialState.selected)) {
                        return Colors.blue;
                      }
                      return Colors.grey[300]!;
                    }),
                    side: BorderSide(color: Colors.grey[400]!, width: 1.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    return FutureBuilder<bool>(
      future: _checkFileExists(widget.file.path),
      builder: (context, snapshot) {
        final fileExists = snapshot.data ?? false;
        
        if (!fileExists) {
          return _buildPlaceholderIcon();
        }

        if (widget.file.type == FileType.image) {
          return Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(
                image: FileImage(File(widget.file.path)),
                fit: BoxFit.cover,
                onError: (exception, stackTrace) {
                  // Fallback to placeholder if image fails to load
                },
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          );
        } else if (widget.file.type == FileType.video) {
          if (_videoThumbnailPath != null) {
            return Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: FileImage(File(_videoThumbnailPath!)),
                  fit: BoxFit.cover,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.5),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            );
          } else if (_isLoadingThumbnail) {
            return Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                color: _getFileColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(_getFileColor()),
                  ),
                ),
              ),
            );
          } else {
            return _buildPlaceholderIcon();
          }
        }

        return _buildPlaceholderIcon();
      },
    );
  }

  Widget _buildPlaceholderIcon() {
    return Container(
      width: 55,
      height: 55,
      decoration: BoxDecoration(
        color: _getFileColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getFileColor().withOpacity(0.3), width: 1.5),
      ),
      child: Center(
        child: Icon(
          _getFileIcon(),
          color: _getFileColor(),
          size: 24,
        ),
      ),
    );
  }

  IconData _getFileIcon() {
    switch (widget.file.type) {
      case FileType.image: return Icons.photo_rounded;
      case FileType.video: return Icons.videocam_rounded;
      case FileType.audio: return Icons.audiotrack_rounded;
      case FileType.document: return Icons.description_rounded;
      default: return Icons.insert_drive_file_rounded;
    }
  }

  Color _getFileColor() {
    switch (widget.file.type) {
      case FileType.image: return Colors.blue;
      case FileType.video: return Colors.green;
      case FileType.audio: return Colors.orange;
      case FileType.document: return Colors.purple;
      default: return Colors.grey;
    }
  }

  Future<bool> _checkFileExists(String path) async {
    try {
      final file = File(path);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
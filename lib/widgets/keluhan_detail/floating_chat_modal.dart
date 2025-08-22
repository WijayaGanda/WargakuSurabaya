import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../utils/app_theme.dart';
import 'image_preview_modal.dart';
import 'full_image_view_modal.dart';

class FloatingChatModal extends StatefulWidget {
  final TextEditingController messageController;
  final File? selectedImage;
  final VoidCallback onSendMessage;
  final Function(File?) onImageSelected;
  final String keluhanName;

  const FloatingChatModal({
    super.key,
    required this.messageController,
    required this.selectedImage,
    required this.onSendMessage,
    required this.onImageSelected,
    required this.keluhanName,
  });

  @override
  State<FloatingChatModal> createState() => _FloatingChatModalState();
}

class _FloatingChatModalState extends State<FloatingChatModal> {
  final FocusNode _focusNode = FocusNode();
  final ImagePicker _imagePicker = ImagePicker();
  File? _currentSelectedImage;

  @override
  void initState() {
    super.initState();
    _currentSelectedImage = widget.selectedImage;
    // Auto focus when modal opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void didUpdateWidget(covariant FloatingChatModal oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sync state when parent updates
    if (widget.selectedImage != _currentSelectedImage) {
      debugPrint('🔄 FloatingChatModal: Syncing selectedImage state');
      debugPrint('   Old: ${_currentSelectedImage?.path}');
      debugPrint('   New: ${widget.selectedImage?.path}');
      setState(() {
        _currentSelectedImage = widget.selectedImage;
      });
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppTheme.primaryRed,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.chat_bubble_outline,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Kirim Pesan - ${widget.keluhanName}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Selected image preview
                  if (_currentSelectedImage != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: RepaintBoundary(
                        // Optimize repaints
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                _currentSelectedImage!,
                                height: 100,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                cacheWidth: 300, // Optimize image loading
                                cacheHeight: 300, // Optimize image loading
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    height: 100,
                                    width: double.infinity,
                                    color: Colors.grey[300],
                                    child: const Icon(
                                      Icons.error_outline,
                                      color: Colors.grey,
                                      size: 32,
                                    ),
                                  );
                                },
                                frameBuilder: (context, child, frame,
                                    wasSynchronouslyLoaded) {
                                  if (wasSynchronouslyLoaded) return child;
                                  return AnimatedOpacity(
                                    opacity: frame == null ? 0 : 1,
                                    duration: const Duration(milliseconds: 200),
                                    child: child,
                                  );
                                },
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _currentSelectedImage = null;
                                  });
                                  widget.onImageSelected(null);
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.all(4),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Text input
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: widget.messageController,
                      focusNode: _focusNode,
                      maxLines: 4,
                      minLines: 1,
                      decoration: const InputDecoration(
                        hintText: 'Ketik pesan Anda...',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(12),
                      ),
                      textInputAction: TextInputAction.newline,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Action buttons
                  Row(
                    children: [
                      // Image picker button
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _currentSelectedImage != null
                              ? () async {
                                  // Show preview modal if image already selected
                                  await ImagePreviewModal.show(
                                    context: context,
                                    imageFile: _currentSelectedImage!,
                                    onDelete: () {
                                      setState(() {
                                        _currentSelectedImage = null;
                                      });
                                      widget.onImageSelected(null);
                                    },
                                    onView: () {
                                      FullImageViewModal.show(
                                        context: context,
                                        imageFile: _currentSelectedImage!,
                                      );
                                    },
                                  );
                                }
                              : () async {
                                  final messenger =
                                      ScaffoldMessenger.of(context);
                                  try {
                                    debugPrint(
                                        'FloatingChatModal: Starting image selection...');
                                    final XFile? image =
                                        await _imagePicker.pickImage(
                                      source: ImageSource.gallery,
                                      maxWidth: 1080,
                                      maxHeight: 1080,
                                      imageQuality: 85,
                                      requestFullMetadata:
                                          false, // Optimize performance
                                    );

                                    if (image != null) {
                                      debugPrint(
                                          'FloatingChatModal: Image selected: ${image.path}');
                                      final file = File(image.path);
                                      final fileSize = await file.length();
                                      debugPrint(
                                          'FloatingChatModal: Image size: $fileSize bytes');

                                      // Check file size (max 1MB)
                                      if (fileSize > 1024 * 1024) {
                                        debugPrint(
                                            'FloatingChatModal: Image too large, showing error');
                                        if (mounted) {
                                          messenger.showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  'Ukuran gambar tidak boleh melebihi 1MB'),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        }
                                        return;
                                      }

                                      debugPrint(
                                          'FloatingChatModal: Calling onImageSelected callback');
                                      setState(() {
                                        debugPrint(
                                            '🖼️ FloatingChatModal: Updating _currentSelectedImage to: ${file.path}');
                                        _currentSelectedImage = file;
                                      });
                                      widget.onImageSelected(file);

                                      // Show preview modal after image is selected
                                      if (mounted) {
                                        await ImagePreviewModal.show(
                                          context: context,
                                          imageFile: file,
                                          onDelete: () {
                                            setState(() {
                                              _currentSelectedImage = null;
                                            });
                                            widget.onImageSelected(null);
                                          },
                                          onView: () {
                                            if (mounted) {
                                              FullImageViewModal.show(
                                                context: context,
                                                imageFile: file,
                                              );
                                            }
                                          },
                                        );
                                      }
                                    } else {
                                      debugPrint(
                                          'FloatingChatModal: No image selected');
                                    }
                                  } catch (e) {
                                    debugPrint(
                                        'FloatingChatModal: Error selecting image: $e');
                                    if (mounted) {
                                      messenger.showSnackBar(
                                        SnackBar(
                                          content:
                                              Text('Gagal memilih gambar: $e'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  }
                                },
                          icon: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Icon(
                                _currentSelectedImage != null
                                    ? Icons.image
                                    : Icons.add_photo_alternate,
                                size: 18,
                              ),
                              if (_currentSelectedImage != null)
                                Positioned(
                                  top: -4,
                                  right: -4,
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: Colors.white, width: 1),
                                    ),
                                    child: const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 8,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          label: Text(_currentSelectedImage != null
                              ? 'Gambar Dipilih'
                              : 'Gambar'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(
                              color: _currentSelectedImage != null
                                  ? Colors.green
                                  : Colors.grey,
                            ),
                            foregroundColor: _currentSelectedImage != null
                                ? Colors.green
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Send button
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            if (widget.messageController.text
                                    .trim()
                                    .isNotEmpty ||
                                _currentSelectedImage != null) {
                              widget.onSendMessage();
                              Navigator.of(context).pop();
                            }
                            String? token = await FirebaseMessaging.instance.getToken();
                            debugPrint(token);
                          },
                          icon: const Icon(Icons.send, size: 18),
                          label: const Text('Kirim'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryRed,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

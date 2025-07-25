import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/keluhan_model.dart';
import '../../providers/keluhan_provider.dart';
import '../../utils/app_theme.dart';

class ChatInputWidget extends StatefulWidget {
  final KeluhanModel keluhan;
  final KeluhanProvider keluhanProvider;
  final TextEditingController messageController;
  final File? selectedImage;
  final Function(File?) onImageSelected;
  final VoidCallback onSendMessage;

  const ChatInputWidget({
    super.key,
    required this.keluhan,
    required this.keluhanProvider,
    required this.messageController,
    required this.selectedImage,
    required this.onImageSelected,
    required this.onSendMessage,
  });

  @override
  State<ChatInputWidget> createState() => _ChatInputWidgetState();
}

class _ChatInputWidgetState extends State<ChatInputWidget> {
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        final file = File(image.path);
        final fileSize = await file.length();

        // Check file size (max 1MB)
        if (fileSize > 1024 * 1024) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Ukuran gambar tidak boleh lebih dari 1MB'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        widget.onImageSelected(file);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memilih gambar'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: AppTheme.lightGrey.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Show selected image preview
            if (widget.selectedImage != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppTheme.lightGrey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        widget.selectedImage!,
                        width: double.infinity,
                        height: 150,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () => widget.onImageSelected(null),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Input row
            Row(
              children: [
                // Image picker button
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: widget.keluhanProvider.isSendingMessage
                        ? AppTheme.grey.withValues(alpha: 0.3)
                        : AppTheme.primaryRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: widget.keluhanProvider.isSendingMessage
                          ? AppTheme.grey.withValues(alpha: 0.5)
                          : AppTheme.primaryRed.withValues(alpha: 0.3),
                    ),
                  ),
                  child: IconButton(
                    onPressed: widget.keluhanProvider.isSendingMessage
                        ? null
                        : _pickImage,
                    icon: Icon(
                      Icons.image,
                      color: widget.keluhanProvider.isSendingMessage
                          ? AppTheme.grey
                          : AppTheme.primaryRed,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Text input
                Expanded(
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: widget.messageController,
                    builder: (context, value, child) {
                      return TextField(
                        controller: widget.messageController,
                        enabled: !widget.keluhanProvider.isSendingMessage,
                        maxLines: null,
                        decoration: InputDecoration(
                          hintText: 'Ketik pesan...',
                          filled: true,
                          fillColor: widget.keluhanProvider.isSendingMessage
                              ? AppTheme.grey.withValues(alpha: 0.2)
                              : AppTheme.lightGrey.withValues(alpha: 0.5),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        style: TextStyle(
                          color: widget.keluhanProvider.isSendingMessage
                              ? AppTheme.grey
                              : AppTheme.darkGrey,
                          fontSize: 14,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),

                // Send button
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: widget.messageController,
                  builder: (context, value, child) {
                    final hasText = value.text.trim().isNotEmpty;
                    final canSend = hasText || widget.selectedImage != null;

                    return Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: widget.keluhanProvider.isSendingMessage
                            ? null
                            : canSend
                                ? AppTheme.primaryGradient
                                : null,
                        color: widget.keluhanProvider.isSendingMessage
                            ? AppTheme.grey.withValues(alpha: 0.3)
                            : !canSend
                                ? AppTheme.lightGrey
                                : null,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: widget.keluhanProvider.isSendingMessage
                            ? null
                            : canSend
                                ? widget.onSendMessage
                                : null,
                        icon: widget.keluhanProvider.isSendingMessage
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppTheme.grey.withValues(alpha: 0.6),
                                  ),
                                ),
                              )
                            : Icon(
                                Icons.send_rounded,
                                color: canSend ? Colors.white : AppTheme.grey,
                                size: 20,
                              ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class ManualEntryAttachmentThumbnail extends StatelessWidget {
  final String imagePath;
  final VoidCallback onDelete;

  const ManualEntryAttachmentThumbnail({
    super.key,
    required this.imagePath,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final file = File(imagePath);
    final exists = imagePath.isNotEmpty && file.existsSync();

    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceVariant,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: exists
                ? Image.file(file, fit: BoxFit.cover)
                : const Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 22,
                      color: AppColors.textMuted,
                    ),
                  ),
          ),
          Positioned(
            top: 2,
            right: 2,
            child: GestureDetector(
              onTap: onDelete,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 11,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

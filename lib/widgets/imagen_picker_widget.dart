import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Grid of selected images with camera/gallery pickers and delete buttons
class ImagePickerWidget extends StatelessWidget {
  final List<String> imagePaths; // local file paths
  final void Function(String path) onImagePicked;
  final void Function(String path) onImageRemoved;
  final int minImages;

  const ImagePickerWidget({
    super.key,
    required this.imagePaths,
    required this.onImagePicked,
    required this.onImageRemoved,
    this.minImages = 1,
  });

  Future<void> _pickFromCamera() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
      maxWidth: 1280,
    );
    if (xFile != null) onImagePicked(xFile.path);
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1280,
    );
    if (xFile != null) onImagePicked(xFile.path);
  }

  @override
  Widget build(BuildContext context) {
    final remaining = minImages - imagePaths.length;
    final meetsMin = imagePaths.length >= minImages;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: _pickFromCamera,
              icon: const Icon(Icons.camera_alt, size: 18),
              label: const Text('Cámara'),
            ),
            const SizedBox(width: 10),
            OutlinedButton.icon(
              onPressed: _pickFromGallery,
              icon: const Icon(Icons.photo_library, size: 18),
              label: const Text('Galería'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Progress indicator
        Row(
          children: [
            Icon(
              meetsMin ? Icons.check_circle : Icons.info_outline,
              size: 16,
              color: meetsMin ? Colors.green : Colors.orange,
            ),
            const SizedBox(width: 4),
            Text(
              meetsMin
                  ? '${imagePaths.length} foto(s) adjunta(s)'
                  : 'Faltan $remaining foto(s) (mínimo $minImages)',
              style: TextStyle(
                fontSize: 12,
                color: meetsMin ? Colors.green.shade700 : Colors.orange.shade800,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        if (imagePaths.isNotEmpty) ...[
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: imagePaths.length,
            itemBuilder: (context, index) {
              final path = imagePaths[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: _isNetworkUrl(path)
                        ? Image.network(path, fit: BoxFit.cover)
                        : Image.file(File(path), fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: GestureDetector(
                      onTap: () => onImageRemoved(path),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(3),
                        child: const Icon(Icons.close,
                            color: Colors.white, size: 14),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }

  bool _isNetworkUrl(String path) =>
      path.startsWith('http://') || path.startsWith('https://');
}

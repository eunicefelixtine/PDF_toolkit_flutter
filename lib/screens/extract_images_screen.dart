import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import '../services/pdf_manipulation_service.dart';
import '../widgets/file_picker_widget.dart';
import '../widgets/action_button_widget.dart';
import '../widgets/pdf_thumbnail.dart';
import '../widgets/app_snackbar.dart';

class ExtractImagesScreen extends StatefulWidget {
  const ExtractImagesScreen({super.key});

  @override
  State<ExtractImagesScreen> createState() => _ExtractImagesScreenState();
}

class _ExtractImagesScreenState extends State<ExtractImagesScreen> {
  PlatformFile? _selectedFile;
  bool _isLoading = false;
  List<_ImageInfo> _extractedImages = [];

  Future<void> _extractImages() async {
    if (kIsWeb) {
      AppSnackBar.info(context, 'L\'extraction d\'images n\'est pas disponible sur le web pour le moment');
      return;
    }
    if (_selectedFile?.path == null) return;
    setState(() => _isLoading = true);

    try {
      final images = await PdfManipulationService.extractImages(
        filePath: _selectedFile!.path!,
      );

      final dir = await PdfManipulationService.saveImagesAsFiles(
        images,
        _selectedFile!.name.replaceAll('.pdf', ''),
      );

      if (mounted) {
        setState(() {
          _extractedImages = images
              .asMap()
              .entries
              .map((e) => _ImageInfo(
                    index: e.key + 1,
                    path: '${dir.path}/page_${e.key + 1}.png',
                    size: e.value.length,
                  ))
              .toList();
        });
        AppSnackBar.shareResult(
          context,
          message: '${images.length} images extraites',
          filePath: dir.path,
          fileName: 'Partager dossier',
        );
      }
    } catch (e) {
      if (mounted) AppSnackBar.error(context, 'Erreur: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes o';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} Ko';
    return '${(bytes / 1048576).toStringAsFixed(1)} Mo';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilePickerWidget(
            label: _selectedFile == null ? 'Choisir un PDF' : _selectedFile!.name,
            onFilesSelected: (files) {
              setState(() {
                _selectedFile = files.first;
                _extractedImages.clear();
              });
            },
          ),
          if (_selectedFile != null) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    PdfThumbnail(file: _selectedFile!, width: 50, height: 70),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_selectedFile!.name,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          Text('${(_selectedFile!.size / 1024).toStringAsFixed(1)} Ko',
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          ActionButtonWidget(
            label: 'Extraire les images',
            isLoading: _isLoading,
            icon: Icons.image,
            onPressed: _selectedFile == null ? null : _extractImages,
          ),
          const SizedBox(height: 16),
          if (_extractedImages.isNotEmpty)
            Text(
              '${_extractedImages.length} images extraites',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: _extractedImages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_not_supported_outlined,
                            size: 48, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text('Les images extraites s\'afficheront ici',
                            style: TextStyle(color: Colors.grey.shade500)),
                      ],
                    ),
                  )
                : GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: _extractedImages.length,
                    itemBuilder: (context, index) {
                      final img = _extractedImages[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Image.file(
                                File(img.path),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: Colors.grey.shade200,
                                  child: const Icon(Icons.image, size: 32),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Image ${img.index}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold, fontSize: 12)),
                                  Text(_formatSize(img.size),
                                      style: TextStyle(
                                          fontSize: 10, color: Colors.grey.shade600)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ImageInfo {
  final int index;
  final String path;
  final int size;

  const _ImageInfo({
    required this.index,
    required this.path,
    required this.size,
  });
}

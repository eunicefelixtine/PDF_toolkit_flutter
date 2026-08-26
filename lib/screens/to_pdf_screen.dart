import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import '../services/pdf_manipulation_service.dart';
import '../services/file_service.dart';
import '../widgets/file_picker_widget.dart';
import '../widgets/action_button_widget.dart';
import '../widgets/app_snackbar.dart';

class ToPdfScreen extends StatefulWidget {
  const ToPdfScreen({super.key});

  @override
  State<ToPdfScreen> createState() => _ToPdfScreenState();
}

class _ToPdfScreenState extends State<ToPdfScreen> {
  PlatformFile? _selectedFile;
  String _fileType = '';
  bool _isLoading = false;

  final List<PlatformFile> _selectedImages = [];
  bool _isImageMode = false;

  bool get _isImage =>
      _fileType == 'jpg' || _fileType == 'jpeg' || _fileType == 'png';

  bool get _hasContent =>
      (_isImageMode && _selectedImages.isNotEmpty) ||
      (!_isImageMode && _selectedFile != null);

  Future<void> _pickImages() async {
    final files = await FileService.pickImageFiles(allowMultiple: true);
    if (files.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(files);
        _isImageMode = true;
        _selectedFile = null;
        _fileType = '';
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
      if (_selectedImages.isEmpty) _isImageMode = false;
    });
  }

  void _clearAllImages() {
    setState(() {
      _selectedImages.clear();
      _isImageMode = false;
    });
  }

  Future<void> _convertToPdf() async {
    if (kIsWeb) {
      AppSnackBar.info(context, 'La conversion en PDF n\'est pas disponible sur le web pour le moment');
      return;
    }
    if (!_hasContent) return;
    setState(() => _isLoading = true);
    try {
      dynamic result;
      if (_isImageMode && _selectedImages.isNotEmpty) {
        final paths = _selectedImages
            .where((f) => f.path != null)
            .map((f) => f.path!)
            .toList();
        result = await PdfManipulationService.imagesToPdf(imagePaths: paths);
      } else if (_selectedFile?.path != null) {
        if (_isImage) {
          result = await PdfManipulationService.imagesToPdf(
              imagePaths: [_selectedFile!.path!]);
        } else if (_fileType == 'docx') {
          result = await PdfManipulationService.docxToPdf(
              filePath: _selectedFile!.path!);
        } else if (_fileType == 'txt') {
          result = await PdfManipulationService.textToPdf(
              filePath: _selectedFile!.path!);
        } else if (_fileType == 'csv') {
          result = await PdfManipulationService.csvToPdf(
              filePath: _selectedFile!.path!);
        } else if (_fileType == 'md') {
          result = await PdfManipulationService.markdownToPdf(
              filePath: _selectedFile!.path!);
        } else {
          if (mounted) {
            AppSnackBar.error(context,
                'Format $_fileType non supporté pour la conversion en PDF');
          }
          return;
        }
      }
      if (mounted && result != null) {
        final msg = _isImageMode
            ? '${_selectedImages.length} image(s) → PDF réussie'
            : 'Conversion $_fileType → PDF réussie';
        AppSnackBar.shareResult(
          context,
          message: '$msg → ${result.path.split('/').last}',
          filePath: result.path,
        );
        setState(() {
          _selectedFile = null;
          _fileType = '';
          _selectedImages.clear();
          _isImageMode = false;
        });
      }
    } catch (e) {
      if (mounted) AppSnackBar.error(context, 'Erreur: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_isImageMode) ...[
            FilePickerWidget(
              label: _selectedFile == null
                  ? 'Choisir un fichier (TXT, MD, CSV, DOCX, Image)'
                  : _selectedFile!.name,
              onFilesSelected: (files) {
                setState(() {
                  _selectedFile = files.first;
                  _fileType = (files.first.extension ?? '').toLowerCase();
                  if (_isImage) _isImageMode = false;
                });
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickImages,
              icon: const Icon(Icons.photo_library, color: Color(0xFF1565C0)),
              label: const Text('Sélectionner plusieurs images'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                side: const BorderSide(color: Color(0xFF1565C0)),
              ),
            ),
          ] else ...[
            Row(
              children: [
                Icon(Icons.photo_library, color: Color(0xFF1565C0)),
                const SizedBox(width: 8),
                Text(
                  '${_selectedImages.length} image(s) sélectionnée(s)',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _clearAllImages,
                  icon: const Icon(Icons.delete_sweep, size: 18),
                  label: const Text('Tout effacer'),
                  style:
                      TextButton.styleFrom(foregroundColor: Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 160,
              child: ReorderableListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _selectedImages.length,
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    if (newIndex > oldIndex) newIndex--;
                    final item = _selectedImages.removeAt(oldIndex);
                    _selectedImages.insert(newIndex, item);
                  });
                },
                itemBuilder: (context, index) {
                  final file = _selectedImages[index];
                  return Padding(
                    key: ValueKey(file.path),
                    padding: const EdgeInsets.only(right: 8),
                    child: Stack(
                      children: [
                        Container(
                          width: 130,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(12)),
                                  child: file.path != null
                                      ? Image.file(
                                          File(file.path!),
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          errorBuilder: (_, __, ___) =>
                                              Container(
                                            color: Colors.grey.shade200,
                                            child: const Icon(Icons.broken_image),
                                          ),
                                        )
                                      : Container(
                                          color: Colors.grey.shade200,
                                          child: const Icon(Icons.image),
                                        ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 4),
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: const BorderRadius.vertical(
                                      bottom: Radius.circular(12)),
                                ),
                                child: Text(
                                  file.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 10),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => _removeImage(index),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.9),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close,
                                  size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 30,
                          left: 4,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '#${index + 1}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickImages,
              icon: const Icon(Icons.add_photo_alternate,
                  color: Color(0xFF1565C0)),
              label: const Text('Ajouter des images'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                side: const BorderSide(color: Color(0xFF1565C0)),
              ),
            ),
          ],
          if (!_isImageMode && _selectedFile != null) ...[
            const SizedBox(height: 20),
            _buildFilePreview(),
          ],
          const Spacer(),
          ActionButtonWidget(
            label: _isImageMode
                ? 'Convertir ${_selectedImages.length} image(s) en PDF'
                : 'Convertir en PDF',
            isLoading: _isLoading,
            icon: Icons.picture_as_pdf,
            onPressed: _hasContent ? _convertToPdf : null,
          ),
        ],
      ),
    );
  }

  Widget _buildFilePreview() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getFileTypeColor(_fileType).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_getFileTypeIcon(_fileType),
                  color: _getFileTypeColor(_fileType), size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_selectedFile!.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getFileTypeColor(_fileType).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _fileType.toUpperCase(),
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: _getFileTypeColor(_fileType)),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  _selectedFile = null;
                  _fileType = '';
                });
              },
              icon: const Icon(Icons.close, color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }

  Color _getFileTypeColor(String type) {
    switch (type) {
      case 'txt':
        return Colors.blue;
      case 'md':
        return Colors.teal;
      case 'csv':
        return Colors.orange;
      case 'docx':
        return Colors.indigo;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Color(0xFF1565C0);
      default:
        return Colors.grey;
    }
  }

  IconData _getFileTypeIcon(String type) {
    switch (type) {
      case 'txt':
        return Icons.text_snippet;
      case 'md':
        return Icons.description;
      case 'csv':
        return Icons.table_chart;
      case 'docx':
        return Icons.article;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }
}

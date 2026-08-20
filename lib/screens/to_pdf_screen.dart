import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../services/pdf_manipulation_service.dart';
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

  bool get _isImage =>
      _fileType == 'jpg' || _fileType == 'jpeg' || _fileType == 'png';

  Future<void> _convertToPdf() async {
    if (_selectedFile?.path == null) return;
    setState(() => _isLoading = true);
    try {
      dynamic result;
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
      }
      if (mounted && result != null) {
        AppSnackBar.shareResult(
          context,
          message:
              'Conversion $_fileType → PDF réussie → ${result.path.split('/').last}',
          filePath: result.path,
        );
        setState(() {
          _selectedFile = null;
          _fileType = '';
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
          FilePickerWidget(
            label: _selectedFile == null
                ? 'Choisir un fichier (TXT, MD, CSV, DOCX, Image)'
                : _selectedFile!.name,
            onFilesSelected: (files) {
              setState(() {
                _selectedFile = files.first;
                _fileType = (files.first.extension ?? '').toLowerCase();
              });
            },
          ),
          const SizedBox(height: 20),
          if (_selectedFile != null)
            Card(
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
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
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
                  ],
                ),
              ),
            ),
          const Spacer(),
          ActionButtonWidget(
            label: 'Convertir en PDF',
            isLoading: _isLoading,
            icon: Icons.picture_as_pdf,
            onPressed: _selectedFile == null ? null : _convertToPdf,
          ),
        ],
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
        return Colors.purple;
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

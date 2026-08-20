import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../services/pdf_manipulation_service.dart';
import '../widgets/file_picker_widget.dart';
import '../widgets/action_button_widget.dart';
import '../widgets/pdf_thumbnail.dart';
import '../widgets/app_snackbar.dart';

class DeleteScreen extends StatefulWidget {
  const DeleteScreen({super.key});

  @override
  State<DeleteScreen> createState() => _DeleteScreenState();
}

class _DeleteScreenState extends State<DeleteScreen> {
  PlatformFile? _selectedFile;
  final TextEditingController _pagesController = TextEditingController();
  bool _isLoading = false;

  Future<void> _deletePages() async {
    if (_selectedFile?.path == null || _pagesController.text.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final result = await PdfManipulationService.deletePages(
        filePath: _selectedFile!.path!,
        pages: _pagesController.text.trim(),
      );
      if (mounted) {
        AppSnackBar.shareResult(
          context,
          message: 'Pages supprimées → ${result.path.split('/').last}',
          filePath: result.path,
        );
        setState(() {
          _selectedFile = null;
          _pagesController.clear();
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
            label: _selectedFile == null ? 'Choisir un PDF' : _selectedFile!.name,
            onFilesSelected: (files) =>
                setState(() => _selectedFile = files.first),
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
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _pagesController,
            decoration: const InputDecoration(
              labelText: 'Pages à supprimer',
              hintText: 'Ex: 1-3, 5',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.delete_sweep),
            ),
          ),
          const SizedBox(height: 20),
          ActionButtonWidget(
            label: 'Supprimer les pages',
            isLoading: _isLoading,
            onPressed:
                (_selectedFile != null && _pagesController.text.isNotEmpty)
                    ? _deletePages
                    : null,
          ),
        ],
      ),
    );
  }
}

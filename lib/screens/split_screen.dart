import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../services/pdf_manipulation_service.dart';
import '../widgets/file_picker_widget.dart';
import '../widgets/action_button_widget.dart';
import '../widgets/pdf_thumbnail.dart';
import '../widgets/app_snackbar.dart';

class SplitScreen extends StatefulWidget {
  const SplitScreen({super.key});

  @override
  State<SplitScreen> createState() => _SplitScreenState();
}

class _SplitScreenState extends State<SplitScreen> {
  PlatformFile? _selectedFile;
  final TextEditingController _rangeController = TextEditingController();
  bool _isLoading = false;

  Future<void> _splitPdf() async {
    if (_selectedFile?.path == null || _rangeController.text.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final result = await PdfManipulationService.splitPdf(
        filePath: _selectedFile!.path!,
        pages: _rangeController.text.trim(),
      );
      if (mounted) {
        AppSnackBar.shareResult(
          context,
          message: 'Découpage réussi → ${result.path.split('/').last}',
          filePath: result.path,
        );
        setState(() {
          _selectedFile = null;
          _rangeController.clear();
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
            controller: _rangeController,
            decoration: const InputDecoration(
              labelText: 'Plage de pages',
              hintText: 'Ex: 1-3, 5, 8-10',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.format_list_numbered),
            ),
          ),
          const SizedBox(height: 20),
          ActionButtonWidget(
            label: 'Découper le fichier',
            isLoading: _isLoading,
            onPressed:
                (_selectedFile != null && _rangeController.text.isNotEmpty)
                    ? _splitPdf
                    : null,
          ),
        ],
      ),
    );
  }
}

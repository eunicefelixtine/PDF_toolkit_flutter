import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import '../services/pdf_manipulation_service.dart';
import '../widgets/file_picker_widget.dart';
import '../widgets/action_button_widget.dart';
import '../widgets/pdf_thumbnail.dart';
import '../widgets/app_snackbar.dart';

class ToImageScreen extends StatefulWidget {
  const ToImageScreen({super.key});

  @override
  State<ToImageScreen> createState() => _ToImageScreenState();
}

class _ToImageScreenState extends State<ToImageScreen> {
  PlatformFile? _selectedFile;
  String _selectedFormat = 'png';
  double _selectedDpi = 150;
  bool _isLoading = false;

  Future<void> _convertToImages() async {
    if (kIsWeb) {
      AppSnackBar.info(context, 'La conversion en images n\'est pas disponible sur le web pour le moment');
      return;
    }
    if (_selectedFile?.path == null) return;
    setState(() => _isLoading = true);
    try {
      final images = await PdfManipulationService.renderPdfToImages(
        filePath: _selectedFile!.path!,
        dpi: _selectedDpi,
      );
      final dir = await PdfManipulationService.saveImagesAsFiles(
        images,
        _selectedFile!.name.replaceAll('.pdf', ''),
      );
      if (mounted) {
        AppSnackBar.shareResult(
          context,
          message:
              '${images.length} pages converties en $_selectedFormat (${_selectedDpi.toInt()} DPI)',
          filePath: dir.path,
          fileName: 'Partager dossier',
        );
        setState(() => _selectedFile = null);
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
          const SizedBox(height: 20),
          const Text('Format :',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'png', label: Text('PNG')),
              ButtonSegment(value: 'jpeg', label: Text('JPEG')),
            ],
            selected: {_selectedFormat},
            onSelectionChanged: (Set<String> selected) =>
                setState(() => _selectedFormat = selected.first),
          ),
          const SizedBox(height: 20),
          const Text('DPI :', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<double>(
            segments: const [
              ButtonSegment(value: 72, label: Text('72')),
              ButtonSegment(value: 150, label: Text('150')),
              ButtonSegment(value: 300, label: Text('300')),
            ],
            selected: {_selectedDpi},
            onSelectionChanged: (Set<double> selected) =>
                setState(() => _selectedDpi = selected.first),
          ),
          const Spacer(),
          ActionButtonWidget(
            label: 'Convertir en images',
            isLoading: _isLoading,
            onPressed: _selectedFile == null ? null : _convertToImages,
          ),
        ],
      ),
    );
  }
}

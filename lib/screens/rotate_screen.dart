import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import '../services/pdf_manipulation_service.dart';
import '../widgets/file_picker_widget.dart';
import '../widgets/action_button_widget.dart';
import '../widgets/pdf_thumbnail.dart';
import '../widgets/app_snackbar.dart';

class RotateScreen extends StatefulWidget {
  const RotateScreen({super.key});

  @override
  State<RotateScreen> createState() => _RotateScreenState();
}

class _RotateScreenState extends State<RotateScreen> {
  PlatformFile? _selectedFile;
  int _selectedAngle = 90;
  bool _isLoading = false;

  Future<void> _rotatePdf() async {
    if (kIsWeb) {
      AppSnackBar.info(context, 'La rotation de pages n\'est pas disponible sur le web pour le moment');
      return;
    }
    if (_selectedFile?.path == null) return;
    setState(() => _isLoading = true);
    try {
      final result = await PdfManipulationService.rotatePages(
        filePath: _selectedFile!.path!,
        angle: _selectedAngle,
      );
      if (mounted) {
        AppSnackBar.shareResult(
          context,
          message:
              'Rotation de ${_selectedAngle}° réussie → ${result.path.split('/').last}',
          filePath: result.path,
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
          const Text('Angle de rotation :',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(
                  value: 90, label: Text('90°'), icon: Icon(Icons.rotate_right)),
              ButtonSegment(
                  value: 180, label: Text('180°'), icon: Icon(Icons.flip)),
              ButtonSegment(
                  value: 270,
                  label: Text('270°'),
                  icon: Icon(Icons.rotate_left)),
            ],
            selected: {_selectedAngle},
            onSelectionChanged: (Set<int> selected) =>
                setState(() => _selectedAngle = selected.first),
          ),
          const Spacer(),
          ActionButtonWidget(
            label: 'Pivoter le PDF',
            isLoading: _isLoading,
            onPressed: _selectedFile == null ? null : _rotatePdf,
          ),
        ],
      ),
    );
  }
}

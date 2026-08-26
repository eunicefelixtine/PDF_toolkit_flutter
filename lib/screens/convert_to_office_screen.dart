import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import '../services/pdf_manipulation_service.dart';
import '../widgets/file_picker_widget.dart';
import '../widgets/action_button_widget.dart';
import '../widgets/pdf_thumbnail.dart';
import '../widgets/app_snackbar.dart';

class ConvertToOfficeScreen extends StatefulWidget {
  const ConvertToOfficeScreen({super.key});

  @override
  State<ConvertToOfficeScreen> createState() => _ConvertToOfficeScreenState();
}

class _ConvertToOfficeScreenState extends State<ConvertToOfficeScreen> {
  PlatformFile? _selectedFile;
  String _targetFormat = 'word';
  bool _isLoading = false;

  Future<void> _convert() async {
    if (kIsWeb) {
      AppSnackBar.info(context, 'La conversion PDF n\'est pas disponible sur le web pour le moment');
      return;
    }
    if (_selectedFile?.path == null) return;
    setState(() => _isLoading = true);

    try {
      dynamic result;
      if (_targetFormat == 'word') {
        result = await PdfManipulationService.pdfToWord(
          filePath: _selectedFile!.path!,
        );
      } else {
        result = await PdfManipulationService.pdfToExcel(
          filePath: _selectedFile!.path!,
        );
      }

      if (mounted) {
        final ext = _targetFormat == 'word' ? 'DOCX' : 'XLSX';
        AppSnackBar.shareResult(
          context,
          message: 'Conversion vers $ext réussie → ${result.path.split('/').last}',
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
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Text('Format de sortie :',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _formatCard(
                  icon: Icons.article,
                  label: 'Word',
                  extension: 'DOCX',
                  color: Colors.blue,
                  isSelected: _targetFormat == 'word',
                  onTap: () => setState(() => _targetFormat = 'word'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _formatCard(
                  icon: Icons.table_chart,
                  label: 'Excel',
                  extension: 'XLSX',
                  color: Colors.green,
                  isSelected: _targetFormat == 'excel',
                  onTap: () => setState(() => _targetFormat = 'excel'),
                ),
              ),
            ],
          ),
          const Spacer(),
          ActionButtonWidget(
            label: 'Convertir en ${_targetFormat == 'word' ? 'Word' : 'Excel'}',
            isLoading: _isLoading,
            icon: _targetFormat == 'word' ? Icons.article : Icons.table_chart,
            onPressed: _selectedFile == null ? null : _convert,
          ),
        ],
      ),
    );
  }

  Widget _formatCard({
    required IconData icon,
    required String label,
    required String extension,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected ? color.withOpacity(0.05) : Colors.transparent,
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: isSelected ? color : Colors.grey),
            const SizedBox(height: 8),
            Text(label,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isSelected ? color : Colors.grey)),
            const SizedBox(height: 4),
            Text(extension,
                style: TextStyle(
                    fontSize: 12,
                    color: isSelected ? color : Colors.grey.shade500)),
          ],
        ),
      ),
    );
  }
}

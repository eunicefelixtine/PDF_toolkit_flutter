import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import '../services/pdf_manipulation_service.dart';
import '../widgets/file_picker_widget.dart';
import '../widgets/action_button_widget.dart';
import '../widgets/pdf_thumbnail.dart';
import '../widgets/app_snackbar.dart';

class AddPageNumbersScreen extends StatefulWidget {
  const AddPageNumbersScreen({super.key});

  @override
  State<AddPageNumbersScreen> createState() => _AddPageNumbersScreenState();
}

class _AddPageNumbersScreenState extends State<AddPageNumbersScreen> {
  PlatformFile? _selectedFile;
  bool _isLoading = false;

  String _position = 'bottom-center';
  String _prefix = '';
  String _suffix = '';
  int _startNumber = 1;

  Future<void> _addPageNumbers() async {
    if (kIsWeb) {
      AppSnackBar.info(context, 'L\'ajout de numéros n\'est pas disponible sur le web pour le moment');
      return;
    }
    if (_selectedFile?.path == null) return;
    setState(() => _isLoading = true);

    try {
      final result = await PdfManipulationService.addPageNumbers(
        filePath: _selectedFile!.path!,
        position: _position,
        prefix: _prefix,
        suffix: _suffix,
        startNumber: _startNumber,
      );

      if (mounted) {
        AppSnackBar.shareResult(
          context,
          message: 'Numéros ajoutés → ${result.path.split('/').last}',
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
      child: SingleChildScrollView(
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
            const Text('Position :',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                    value: 'top-center',
                    label: Text('Haut'),
                    icon: Icon(Icons.vertical_align_top)),
                ButtonSegment(
                    value: 'bottom-center',
                    label: Text('Bas'),
                    icon: Icon(Icons.vertical_align_bottom)),
              ],
              selected: {_position},
              onSelectionChanged: (Set<String> selected) =>
                  setState(() => _position = selected.first),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Préfixe',
                      hintText: 'Ex: Page ',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (value) => _prefix = value,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Suffixe',
                      hintText: 'Ex: /10',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (value) => _suffix = value,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Numéro de départ :'),
                const SizedBox(width: 12),
                SizedBox(
                  width: 80,
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    controller: TextEditingController(text: '$_startNumber'),
                    onChanged: (value) {
                      _startNumber = int.tryParse(value) ?? 1;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              color: Color(0xFFE3F2FD),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.preview, color: Color(0xFF1565C0)),
                    const SizedBox(width: 12),
                    Text(
                      'Aperçu : ${_prefix}1${_suffix}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ActionButtonWidget(
              label: 'Ajouter les numéros de page',
              isLoading: _isLoading,
              icon: Icons.format_list_numbered,
              onPressed: _selectedFile == null ? null : _addPageNumbers,
            ),
          ],
        ),
      ),
    );
  }
}

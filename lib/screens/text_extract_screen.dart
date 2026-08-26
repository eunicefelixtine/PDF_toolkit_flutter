import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import '../services/pdf_manipulation_service.dart';
import '../services/file_service.dart';
import '../widgets/file_picker_widget.dart';
import '../widgets/action_button_widget.dart';
import '../widgets/pdf_thumbnail.dart';
import '../widgets/app_snackbar.dart';

class TextExtractScreen extends StatefulWidget {
  const TextExtractScreen({super.key});

  @override
  State<TextExtractScreen> createState() => _TextExtractScreenState();
}

class _TextExtractScreenState extends State<TextExtractScreen> {
  PlatformFile? _selectedFile;
  String _extractedText = '';
  bool _isLoading = false;

  Future<void> _extractText() async {
    final selectedFile = _selectedFile;
    if (selectedFile == null) return;
    
    if (kIsWeb) {
      AppSnackBar.info(context, 'L\'extraction de texte n\'est pas disponible sur le web pour le moment');
      return;
    }
    
    setState(() => _isLoading = true);
    try {
      final filePath = await FileService.ensureFilePath(selectedFile);
      if (filePath == null) {
        throw Exception('Impossible d\'accéder au fichier');
      }
      final text = await PdfManipulationService.extractText(
        filePath: filePath,
      );
      if (mounted) {
        setState(() => _extractedText = text);
        AppSnackBar.success(context, 'Extraction réussie');
      }
    } catch (e) {
      if (mounted) AppSnackBar.error(context, 'Erreur: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _exportToTxt() async {
    if (_extractedText.isEmpty) return;
    try {
      final dir = await FileService.getOutputDirectory();
      final file = File(
          '$dir/${_selectedFile!.name.replaceAll('.pdf', '')}_texte.txt');
      await file.writeAsString(_extractedText);
      if (mounted) {
        AppSnackBar.shareResult(
          context,
          message: 'Exporté → ${file.path.split('/').last}',
          filePath: file.path,
        );
      }
    } catch (e) {
      if (mounted) AppSnackBar.error(context, 'Erreur export: $e');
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
                ? 'Choisir un PDF à analyser'
                : _selectedFile!.name,
            onFilesSelected: (files) {
              setState(() {
                _selectedFile = files.first;
                _extractedText = '';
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
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          Text(
                              '${(_selectedFile!.size / 1024).toStringAsFixed(1)} Ko',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ActionButtonWidget(
                  label: 'Extraire le texte',
                  isLoading: _isLoading,
                  onPressed:
                      _selectedFile == null ? null : _extractText,
                ),
              ),
              if (_extractedText.isNotEmpty) ...[
                const SizedBox(width: 8),
                _actionCircleButton(
                  icon: Icons.copy,
                  tooltip: 'Copier tout',
                  onPressed: () {
                    Clipboard.setData(
                        ClipboardData(text: _extractedText));
                    AppSnackBar.success(context, 'Texte copié dans le presse-papier');
                  },
                ),
                const SizedBox(width: 8),
                _actionCircleButton(
                  icon: Icons.save_alt,
                  tooltip: 'Exporter en .txt',
                  onPressed: _exportToTxt,
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 150),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey.shade50,
              ),
              child: _extractedText.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.text_snippet,
                              size: 48, color: Colors.grey.shade300),
                          const SizedBox(height: 12),
                          Text(
                            'Le texte extrait s\'affichera ici',
                            style: TextStyle(color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: SelectableText(
                        _extractedText,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionCircleButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: Container(
        decoration: BoxDecoration(
          color: Color(0xFF1565C0),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: Icon(icon, color: Colors.white, size: 20),
          onPressed: onPressed,
        ),
      ),
    );
  }
}

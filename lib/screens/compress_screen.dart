import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../services/pdf_manipulation_service.dart';
import '../widgets/file_picker_widget.dart';
import '../widgets/action_button_widget.dart';
import '../widgets/pdf_thumbnail.dart';
import '../widgets/app_snackbar.dart';

class CompressScreen extends StatefulWidget {
  const CompressScreen({super.key});

  @override
  State<CompressScreen> createState() => _CompressScreenState();
}

class _CompressScreenState extends State<CompressScreen> {
  PlatformFile? _selectedFile;
  int _quality = 75;
  bool _isLoading = false;
  Map<String, dynamic>? _compressionResult;

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes o';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} Ko';
    return '${(bytes / 1048576).toStringAsFixed(1)} Mo';
  }

  Future<void> _compressPdf() async {
    if (_selectedFile?.path == null) return;
    setState(() {
      _isLoading = true;
      _compressionResult = null;
    });
    try {
      final result = await PdfManipulationService.compressPdf(
        filePath: _selectedFile!.path!,
        imageQuality: _quality,
      );
      final info = PdfManipulationService.calculateCompressionInfo(
        originalSize: _selectedFile!.size,
        compressedSize: result.lengthSync(),
      );
      if (mounted) {
        setState(() => _compressionResult = info);
        AppSnackBar.shareResult(
          context,
          message: 'Compression réussie : -${info['reductionPercentage']}%',
          filePath: result.path,
        );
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
            onFilesSelected: (files) {
              setState(() {
                _selectedFile = files.first;
                _compressionResult = null;
              });
            },
          ),
          if (_selectedFile != null) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    PdfThumbnail(file: _selectedFile!, width: 50, height: 70),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_selectedFile!.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text(
                          'Taille : ${_formatSize(_selectedFile!.size)}',
                          style: TextStyle(
                              fontSize: 14,
                              color: Colors.deepPurple.shade700,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Text('Qualité des images :',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: _quality.toDouble(),
                  min: 10,
                  max: 100,
                  divisions: 9,
                  label: '$_quality%',
                  onChanged: (value) =>
                      setState(() => _quality = value.toInt()),
                ),
              ),
              Container(
                width: 52,
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.deepPurple.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('$_quality%',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple)),
              ),
            ],
          ),
          if (_compressionResult != null) ...[
            const SizedBox(height: 16),
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.check_circle,
                            color: Colors.green, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          'Réduction de ${_compressionResult!['reductionPercentage']}%',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.green),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _sizeRow('Avant',
                        _formatSize(_compressionResult!['originalSize'])),
                    _sizeRow('Après',
                        _formatSize(_compressionResult!['compressedSize'])),
                    _sizeRow('Économie',
                        _formatSize(_compressionResult!['reductionBytes']),
                        highlight: true),
                  ],
                ),
              ),
            ),
          ],
          const Spacer(),
          ActionButtonWidget(
            label: 'Compresser le PDF',
            isLoading: _isLoading,
            icon: Icons.compress,
            onPressed: _selectedFile == null ? null : _compressPdf,
          ),
        ],
      ),
    );
  }

  Widget _sizeRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade700)),
          Text(
            value,
            style: TextStyle(
              fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
              color: highlight ? Colors.green.shade700 : null,
            ),
          ),
        ],
      ),
    );
  }
}

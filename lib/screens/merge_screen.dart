import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../services/pdf_manipulation_service.dart';
import '../widgets/file_picker_widget.dart';
import '../widgets/action_button_widget.dart';
import '../widgets/pdf_thumbnail.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/app_snackbar.dart';

class MergeScreen extends StatefulWidget {
  const MergeScreen({super.key});

  @override
  State<MergeScreen> createState() => _MergeScreenState();
}

class _MergeScreenState extends State<MergeScreen> {
  List<PlatformFile> _selectedFiles = [];
  bool _isLoading = false;

  void _removeFile(int index) {
    setState(() => _selectedFiles.removeAt(index));
  }

  Future<void> _mergePdfs() async {
    if (kIsWeb) {
      AppSnackBar.info(context, 'La fusion de PDF n\'est pas disponible sur le web pour le moment');
      return;
    }
    setState(() => _isLoading = true);
    try {
      final filePaths = _selectedFiles
          .where((f) => f.path != null)
          .map((f) => f.path!)
          .toList();
      final result = await PdfManipulationService.mergePdfs(filePaths);

      if (mounted) {
        AppSnackBar.success(
          context,
          'Fusion réussie → ${result.path.split('/').last}',
          actionLabel: 'Partager',
          onAction: () => _shareResult(result.path),
        );
        setState(() => _selectedFiles.clear());
      }
    } catch (e) {
      if (mounted) AppSnackBar.error(context, 'Erreur: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _shareResult(String path) {
    Share.shareXFiles([XFile(path)]);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          FilePickerWidget(
            label: 'Sélectionner des fichiers PDF',
            allowMultiple: true,
            onFilesSelected: (files) =>
                setState(() => _selectedFiles.addAll(files)),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _selectedFiles.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.merge_type,
                    title: 'Aucun fichier sélectionné',
                    subtitle: 'Sélectionnez 2 PDF ou plus\npour les fusionner',
                    iconColor: Colors.blue,
                  )
                : ListView.builder(
                    itemCount: _selectedFiles.length,
                    itemBuilder: (context, index) {
                      final file = _selectedFiles[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          leading: PdfThumbnail(file: file),
                          title: Text(file.name,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(
                              '${(file.size / 1024).toStringAsFixed(1)} Ko'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red),
                            onPressed: () => _removeFile(index),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_selectedFiles.length >= 2)
            ActionButtonWidget(
              label: 'Fusionner les ${_selectedFiles.length} PDF',
              isLoading: _isLoading,
              onPressed: _mergePdfs,
            ),
        ],
      ),
    );
  }
}

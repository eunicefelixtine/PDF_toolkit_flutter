import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../services/file_service.dart';

class FilePickerWidget extends StatelessWidget {
  final String label;
  final bool allowMultiple;
  final Function(List<PlatformFile> files) onFilesSelected;
  final bool isForImages;

  const FilePickerWidget({
    super.key,
    required this.label,
    required this.onFilesSelected,
    this.allowMultiple = false,
    this.isForImages = false,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () async {
        final files = isForImages
            ? await FileService.pickImageFiles(allowMultiple: allowMultiple)
            : await FileService.pickPdfFiles(allowMultiple: allowMultiple);

        if (files.isNotEmpty) {
          onFilesSelected(files);
        }
      },
      icon: Icon(
        isForImages ? Icons.image : Icons.picture_as_pdf,
        color: Colors.deepPurple,
      ),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        side: const BorderSide(color: Colors.deepPurple),
      ),
    );
  }
}

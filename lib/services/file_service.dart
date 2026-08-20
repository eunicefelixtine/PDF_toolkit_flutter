import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class FileService {
  static Future<List<PlatformFile>> pickPdfFiles({bool allowMultiple = false}) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: allowMultiple,
    );
    return result?.files ?? [];
  }

  static Future<PlatformFile?> pickSinglePdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    return result?.files.first;
  }

  static Future<List<PlatformFile>> pickImageFiles({bool allowMultiple = false}) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'bmp', 'tiff', 'webp'],
      allowMultiple: allowMultiple,
    );
    return result?.files ?? [];
  }

  static Future<List<PlatformFile>> pickConvertibleFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt', 'md', 'csv', 'docx', 'jpg', 'jpeg', 'png'],
      allowMultiple: false,
    );
    return result?.files ?? [];
  }

  static Future<String> getOutputDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final pdfDir = Directory(path.join(directory.path, 'PDFToolkit'));

    if (!await pdfDir.exists()) {
      await pdfDir.create(recursive: true);
    }

    return pdfDir.path;
  }

  static Future<File> saveOutputFile({
    required String fileName,
    required List<int> bytes,
  }) async {
    final outputDir = await getOutputDirectory();
    final filePath = path.join(outputDir, fileName);
    final file = File(filePath);
    return await file.writeAsBytes(bytes);
  }

  static String generateOutputName(String originalName, String suffix) {
    final baseName = path.basenameWithoutExtension(originalName);
    return '${baseName}_$suffix.pdf';
  }
}

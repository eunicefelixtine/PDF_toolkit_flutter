import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class FileService {
  // Cache en mémoire pour le web
  static final Map<String, List<int>> _webFileCache = {};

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
    return result?.files.isNotEmpty == true ? result!.files.first : null;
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

  static Future<String?> getOutputDirectory() async {
    if (kIsWeb) return null;
    final directory = await getApplicationDocumentsDirectory();
    final pdfDir = Directory(path.join(directory.path, 'PDFToolkit'));

    if (!await pdfDir.exists()) {
      await pdfDir.create(recursive: true);
    }

    return pdfDir.path;
  }

  static Future<String?> ensureFilePath(PlatformFile file) async {
    if (file.path != null) return file.path!;
    final bytes = file.bytes;
    if (bytes == null) {
      throw StateError('Le fichier sélectionné est inaccessible');
    }

    if (kIsWeb) {
      // Sur le web, les octets sont stockés en mémoire
      // Les services PDF doivent les accepter directement
      return null; // Pas de chemin pour le web
    }

    final directory = await getTemporaryDirectory();
    final filePath = path.join(directory.path, file.name);
    await File(filePath).writeAsBytes(bytes, flush: true);
    return filePath;
  }

  static List<int>? getFileBytes(PlatformFile file) {
    return file.bytes;
  }

  static Future<File> saveOutputFile({
    required String fileName,
    required List<int> bytes,
  }) async {
    if (kIsWeb) {
      // Sur le web, stocker en cache mémoire et retourner un File fictif
      final virtualPath = '/web-cache/$fileName';
      _webFileCache[virtualPath] = bytes;
      return File(virtualPath);
    }
    final outputDir = await getOutputDirectory();
    if (outputDir == null) throw Exception('Impossible d\'accéder au répertoire de sortie');
    final filePath = path.join(outputDir, fileName);
    final file = File(filePath);
    return await file.writeAsBytes(bytes);
  }

  static void downloadFile(List<int> bytes, String fileName) {
    if (!kIsWeb) return;
    // Sur le web, utiliser le widget HTML pour télécharger
    // (À implémenter avec conduite HTML si nécessaire)
  }

  static String generateOutputName(String originalName, String suffix) {
    final baseName = path.basenameWithoutExtension(originalName);
    return '${baseName}_$suffix.pdf';
  }
}

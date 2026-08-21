import 'dart:async';
import 'dart:io';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class SharedPdfService {
  static final SharedPdfService _instance = SharedPdfService._internal();
  factory SharedPdfService() => _instance;
  SharedPdfService._internal();

  final ReceiveSharingIntent _intent = ReceiveSharingIntent.instance;
  final StreamController<List<SharedPdfFile>> _filesController =
      StreamController<List<SharedPdfFile>>.broadcast();

  Stream<List<SharedPdfFile>> get receivedFiles => _filesController.stream;

  List<SharedPdfFile> _pendingFiles = [];

  Future<void> init() async {
    final initialFiles = await _intent.getInitialMedia();
    if (initialFiles.isNotEmpty) {
      _processFiles(initialFiles);
    }

    _intent.getMediaStream().listen((List<SharedMediaFile> files) {
      if (files.isNotEmpty) {
        _processFiles(files);
      }
    });
  }

  Future<void> _processFiles(List<SharedMediaFile> files) async {
    final pdfFiles = <SharedPdfFile>[];

    for (final file in files) {
      if (file.path.endsWith('.pdf')) {
        final originalFile = File(file.path);
        if (await originalFile.exists()) {
          final dir = await getApplicationDocumentsDirectory();
          final destPath = p.join(dir.path, 'PDFToolkit', 'received',
              p.basename(file.path));
          final destFile = File(destPath);

          if (!await destFile.parent.exists()) {
            await destFile.parent.create(recursive: true);
          }

          await originalFile.copy(destPath);

          final stat = await destFile.stat();
          pdfFiles.add(SharedPdfFile(
            name: p.basename(file.path),
            path: destPath,
            size: stat.size,
            receivedAt: DateTime.now(),
          ));
        }
      }
    }

    if (pdfFiles.isNotEmpty) {
      _pendingFiles.addAll(pdfFiles);
      _filesController.add(_pendingFiles);
    }
  }

  List<SharedPdfFile> getPendingFiles() => List.unmodifiable(_pendingFiles);

  void clearPendingFiles() {
    _pendingFiles.clear();
    _filesController.add([]);
  }

  void dispose() {
    _filesController.close();
  }
}

class SharedPdfFile {
  final String name;
  final String path;
  final int size;
  final DateTime receivedAt;

  const SharedPdfFile({
    required this.name,
    required this.path,
    required this.size,
    required this.receivedAt,
  });

  String get formattedSize {
    if (size < 1024) return '$size o';
    if (size < 1048576) return '${(size / 1024).toStringAsFixed(1)} Ko';
    return '${(size / 1048576).toStringAsFixed(1)} Mo';
  }
}

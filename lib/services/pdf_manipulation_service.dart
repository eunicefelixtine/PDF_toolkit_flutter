import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart' as pw;
import 'package:pdf_manipulator/pdf_manipulator.dart';
import 'package:pdf_manipulator/io.dart';
import 'file_service.dart';

class PdfManipulationService {
  static Future<File> mergePdfs(List<String> filePaths) async {
    final pdf = Pdf();
    final sources = filePaths.map((p) => FileSource(File(p))).toList();
    final output = MemorySink();

    await pdf.merge(sources, output);
    final bytes = output.takeBytes();
    await pdf.dispose();

    final outputName = FileService.generateOutputName(
      'merged',
      DateTime.now().millisecondsSinceEpoch.toString(),
    );
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<File> splitPdf({
    required String filePath,
    required String pages,
  }) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final output = MemorySink();

    await pdf.extractPages(source, output, pages: pages);
    final bytes = output.takeBytes();
    await pdf.dispose();

    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last,
      'split',
    );
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<File> deletePages({
    required String filePath,
    required String pages,
  }) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final output = MemorySink();

    await pdf.deletePages(source, output, pages: pages);
    final bytes = output.takeBytes();
    await pdf.dispose();

    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last,
      'deleted',
    );
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<File> rotatePages({
    required String filePath,
    required int angle,
    String? pages,
  }) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final output = MemorySink();

    final rotationAngle = angle == 90
        ? PdfRotationAngle.deg90
        : angle == 180
            ? PdfRotationAngle.deg180
            : PdfRotationAngle.deg270;

    await pdf.rotatePages(source, output,
        angle: rotationAngle, pages: pages ?? 'all');
    final bytes = output.takeBytes();
    await pdf.dispose();

    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last,
      'rotated_$angle',
    );
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<int> getPageCount({required String filePath}) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final doc = await pdf.open(source);
    final count = doc.pageCount;
    await doc.dispose();
    await pdf.dispose();
    return count;
  }

  static Future<List<Uint8List>> renderPages({
    required String filePath,
    required List<int> pages,
    double dpi = 72,
  }) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final doc = await pdf.open(source);

    final pageImages = <Uint8List>[];
    await for (final page in doc.render(
      pages: PdfPages.fromList(pages),
      size: PdfRenderSize.dpi(dpi),
    )) {
      pageImages.add(page.data);
    }

    await doc.dispose();
    await pdf.dispose();

    return pageImages;
  }

  static Future<File> reorderPages({
    required String filePath,
    required List<int> newOrder,
  }) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final output = MemorySink();

    await pdf.reorderPages(source, output, order: newOrder);
    final bytes = output.takeBytes();
    await pdf.dispose();

    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last,
      'reordered',
    );
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<File> compressPdf({
    required String filePath,
    int imageQuality = 75,
  }) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final output = MemorySink();

    await pdf.compress(source, output, imageQuality: imageQuality);
    final bytes = output.takeBytes();
    await pdf.dispose();

    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last,
      'compressed',
    );
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<String> extractText({
    required String filePath,
    String? pages,
  }) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final doc = await pdf.open(source);

    final text = await doc.extract(
      pages: pages != null ? PdfPages specification(pages) : PdfPages.all(),
    );

    await doc.dispose();
    await pdf.dispose();

    return text;
  }

  static Future<List<Uint8List>> renderPdfToImages({
    required String filePath,
    required double dpi,
    String? pages,
  }) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final doc = await pdf.open(source);

    final images = <Uint8List>[];
    await for (final page in doc.render(
      pages: pages != null ? PdfPages specification(pages) : PdfPages.all(),
      size: PdfRenderSize.dpi(dpi),
    )) {
      images.add(page.data);
    }

    await doc.dispose();
    await pdf.dispose();

    return images;
  }

  static Future<File> imagesToPdf({
    required List<String> imagePaths,
  }) async {
    final pdf = Pdf();
    final output = MemorySink();

    final imageSources = imagePaths
        .map((p) => PdfImageSource.file(File(p)))
        .toList();

    await pdf.imagesToPdf(imageSources, output);
    final bytes = output.takeBytes();
    await pdf.dispose();

    final outputName = 'images_${DateTime.now().millisecondsSinceEpoch}.pdf';
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<File> docxToPdf({required String filePath}) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final output = MemorySink();

    await pdf.convertToPdf(source, output);
    final bytes = output.takeBytes();
    await pdf.dispose();

    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last.replaceAll('.docx', ''),
      'converted',
    );
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<File> textToPdf({required String filePath}) async {
    final content = await File(filePath).readAsString();
    final doc = pw.Document();

    final lines = content.split('\n');
    final chunks = <String>[];
    var current = '';

    for (final line in lines) {
      if (current.length + line.length > 3000) {
        chunks.add(current);
        current = line;
      } else {
        current = current.isEmpty ? line : '$current\n$line';
      }
    }
    if (current.isNotEmpty) chunks.add(current);

    for (final chunk in chunks) {
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) => pw.Paragraph(
            text: chunk,
            style: const pw.TextStyle(fontSize: 12),
          ),
        ),
      );
    }

    final bytes = await doc.save();
    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last,
      'to_pdf',
    );
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<File> csvToPdf({required String filePath}) async {
    final content = await File(filePath).readAsString();
    final doc = pw.Document();

    final rows = content
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .map((l) => l.split(',').map((c) => c.trim()).toList())
        .toList();

    if (rows.isEmpty) {
      doc.addPage(pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Paragraph(text: 'Fichier CSV vide'),
      ));
    } else {
      doc.addPage(pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.TableHelper.fromTextArray(
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          headers: rows.first,
          data: rows.length > 1 ? rows.sublist(1) : [],
        ),
      ));
    }

    final bytes = await doc.save();
    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last,
      'to_pdf',
    );
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<File> markdownToPdf({required String filePath}) async {
    final content = await File(filePath).readAsString();
    final doc = pw.Document();
    final lines = content.split('\n');

    final List<pw.Widget> widgets = [];
    for (final line in lines) {
      if (line.startsWith('### ')) {
        widgets.add(pw.Padding(
          padding: const pw.EdgeInsets.only(top: 12),
          child: pw.Text(line.substring(4),
              style: pw.TextStyle(
                  fontSize: 14, fontWeight: pw.FontWeight.bold)),
        ));
      } else if (line.startsWith('## ')) {
        widgets.add(pw.Padding(
          padding: const pw.EdgeInsets.only(top: 16),
          child: pw.Text(line.substring(3),
              style: pw.TextStyle(
                  fontSize: 18, fontWeight: pw.FontWeight.bold)),
        ));
      } else if (line.startsWith('# ')) {
        widgets.add(pw.Padding(
          padding: const pw.EdgeInsets.only(top: 20),
          child: pw.Text(line.substring(2),
              style: pw.TextStyle(
                  fontSize: 24, fontWeight: pw.FontWeight.bold)),
        ));
      } else if (line.startsWith('- ')) {
        widgets.add(pw.Bullet(text: line.substring(2),
            style: const pw.TextStyle(fontSize: 12)));
      } else if (line.trim().isEmpty) {
        widgets.add(pw.SizedBox(height: 8));
      } else {
        widgets.add(pw.Paragraph(
          text: line,
          style: const pw.TextStyle(fontSize: 12),
        ));
      }
    }

    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (context) => widgets,
    ));

    final bytes = await doc.save();
    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last,
      'to_pdf',
    );
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<List<Uint8List>> extractImages({
    required String filePath,
  }) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final doc = await pdf.open(source);

    final images = <Uint8List>[];
    await for (final img in doc.extractImages()) {
      images.add(img.bytes);
    }

    await doc.dispose();
    await pdf.dispose();

    return images;
  }

  static Future<File> addPageNumbers({
    required String filePath,
    String position = 'bottom-center',
    String prefix = '',
    String suffix = '',
    int startNumber = 1,
  }) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final doc = await pdf.open(source);
    final pageCount = doc.pageCount;
    await doc.dispose();
    await pdf.dispose();

    final overlay = pw.Document();

    for (var i = 0; i < pageCount; i++) {
      final pageNum = startNumber + i;
      final label = '$prefix$pageNum$suffix';

      overlay.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) => pw.Column(
            mainAxisAlignment: position == 'top-center'
                ? pw.MainAxisAlignment.start
                : pw.MainAxisAlignment.end,
            children: [
              if (position == 'top-center')
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 20),
                  child: pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
                )
              else
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 20),
                  child: pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
                ),
            ],
          ),
        ),
      );
    }

    final overlayBytes = await overlay.save();
    final output = MemorySink();

    final pdf2 = Pdf();
    final originalSource = FileSource(File(filePath));
    final overlaySource = MemorySource(overlayBytes);

    await pdf2.merge([originalSource, overlaySource], output);
    await pdf2.dispose();

    final bytes = output.takeBytes();
    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last,
      'numbered',
    );
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<File> pdfToWord({
    required String filePath,
  }) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final output = MemorySink();

    await pdf.convertTo(source, output, format: PdfConvertFormat.docx);
    final bytes = output.takeBytes();
    await pdf.dispose();

    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last.replaceAll('.pdf', ''),
      'word',
    );

    final outputDir = await FileService.getOutputDirectory();
    final file = File('$outputDir/$outputName.docx');
    return await file.writeAsBytes(bytes);
  }

  static Future<File> pdfToExcel({
    required String filePath,
  }) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final output = MemorySink();

    await pdf.convertTo(source, output, format: PdfConvertFormat.xlsx);
    final bytes = output.takeBytes();
    await pdf.dispose();

    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last.replaceAll('.pdf', ''),
      'excel',
    );

    final outputDir = await FileService.getOutputDirectory();
    final file = File('$outputDir/$outputName.xlsx');
    return await file.writeAsBytes(bytes);
  }

  static Future<File> saveImagesAsFiles(List<Uint8List> images, String baseName) async {
    final outputDir = await FileService.getOutputDirectory();
    final dirPath = '$outputDir/$baseName';
    final dir = Directory(dirPath);
    if (!await dir.exists()) await dir.create(recursive: true);

    for (var i = 0; i < images.length; i++) {
      final file = File('$dirPath/page_${i + 1}.png');
      await file.writeAsBytes(images[i]);
    }
    return dir;
  }

  static Map<String, dynamic> calculateCompressionInfo({
    required int originalSize,
    required int compressedSize,
  }) {
    final reduction = originalSize - compressedSize;
    final percentage = (reduction / originalSize * 100);
    return {
      'originalSize': originalSize,
      'compressedSize': compressedSize,
      'reductionBytes': reduction,
      'reductionPercentage': percentage.toStringAsFixed(1),
    };
  }
}

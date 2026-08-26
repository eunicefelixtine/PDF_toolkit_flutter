import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart' as pw;
import 'package:pdf/widgets.dart' as widgets;
import 'package:pdf_manipulator/pdf_manipulator.dart';
import 'package:pdf_manipulator/io.dart';
import 'package:path/path.dart' as path;
import 'file_service.dart';

class PdfManipulationService {
  static List<int> _parsePageRange(String pages) {
    final result = <int>[];
    final parts = pages.split(',');
    for (final part in parts) {
      final trimmed = part.trim();
      if (trimmed.isEmpty) continue;
      if (trimmed.contains('-')) {
        final range = trimmed.split('-');
        if (range.length != 2) {
          throw const FormatException('Plage de pages invalide');
        }
        final start = int.parse(range[0].trim());
        final end = int.parse(range[1].trim());
        if (start < 1 || end < start) {
          throw const FormatException('Plage de pages invalide');
        }
        for (var i = start; i <= end; i++) {
          result.add(i - 1);
        }
      } else {
        final page = int.parse(trimmed);
        if (page < 1) {
          throw const FormatException('Le numéro de page doit être positif');
        }
        result.add(page - 1);
      }
    }
    if (result.isEmpty) {
      throw const FormatException('Aucune page sélectionnée');
    }
    return result;
  }

  static Future<File> mergePdfs(List<String> filePaths) async {
    final pdf = Pdf();
    final sources = filePaths.map((p) => FileSource(File(p))).toList();
    final output = MemorySink();
    await pdf.merge(sources, output);
    final bytes = output.takeBytes();
    await pdf.dispose();
    final outputName = FileService.generateOutputName(
      'merged', DateTime.now().millisecondsSinceEpoch.toString());
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<File> splitPdf({
    required String filePath,
    required String pages,
  }) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final output = MemorySink();
    final pageNums = _parsePageRange(pages);
    await pdf.extractPages(source, output, pages: pageNums);
    final bytes = output.takeBytes();
    await pdf.dispose();
    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last, 'split');
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<File> deletePages({
    required String filePath,
    required String pages,
  }) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final output = MemorySink();
    final pageNums = _parsePageRange(pages);
    await pdf.deletePages(source, output, pages: pageNums);
    final bytes = output.takeBytes();
    await pdf.dispose();
    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last, 'deleted');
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
    if (pages == null || pages == 'all') {
      await pdf.rotateAllPages(source, output, degrees: angle);
    } else {
      final pageNums = _parsePageRange(pages);
      final pageMap = {for (final p in pageNums) p: angle};
      await pdf.rotatePages(source, output, pages: pageMap);
    }
    final bytes = output.takeBytes();
    await pdf.dispose();
    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last, 'rotated_$angle');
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
    final pdfPages = PdfPages.list(pages);
    final size = PdfRenderSize.thumbnail((dpi * 8.5).toInt());
    final pageImages = <Uint8List>[];
    await for (final page in doc.render(pages: pdfPages, size: size)) {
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
      File(filePath).uri.pathSegments.last, 'reordered');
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
      File(filePath).uri.pathSegments.last, 'compressed');
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<String> extractText({
    required String filePath,
    String? pages,
  }) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final doc = await pdf.open(source);
    final pdfPages = pages != null
        ? PdfPages.list(_parsePageRange(pages))
        : const PdfPages.all();
    final text = await doc.extract(pages: pdfPages);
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
    final pdfPages = pages != null
        ? PdfPages.list(_parsePageRange(pages))
        : const PdfPages.all();
    final size = PdfRenderSize.thumbnail((dpi * 8.5).toInt());
    final images = <Uint8List>[];
    await for (final page in doc.render(pages: pdfPages, size: size)) {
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
        .map((p) => FileSource(File(p)))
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
    await pdf.convertToPdf(source, output, format: PdfDocumentFormat.docx);
    final bytes = output.takeBytes();
    await pdf.dispose();
    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last, 'converted');
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<File> textToPdf({required String filePath}) async {
    final content = await File(filePath).readAsString();
    final doc = widgets.Document();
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
        widgets.Page(
          pageFormat: pw.PdfPageFormat.a4,
          build: (context) => widgets.Paragraph(
            text: chunk,
            style: const widgets.TextStyle(fontSize: 12),
          ),
        ),
      );
    }
    final bytes = await doc.save();
    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last, 'to_pdf');
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<File> csvToPdf({required String filePath}) async {
    final content = await File(filePath).readAsString();
    final doc = widgets.Document();
    final rows = content
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .map((l) => l.split(',').map((c) => c.trim()).toList())
        .toList();
    if (rows.isEmpty) {
      doc.addPage(widgets.Page(
        pageFormat: pw.PdfPageFormat.a4,
        build: (context) => widgets.Paragraph(text: 'Fichier CSV vide'),
      ));
    } else {
      doc.addPage(widgets.Page(
        pageFormat: pw.PdfPageFormat.a4,
        build: (context) => widgets.TableHelper.fromTextArray(
          headerStyle: widgets.TextStyle(fontWeight: widgets.FontWeight.bold),
          headers: rows.first,
          data: rows.length > 1 ? rows.sublist(1) : [],
        ),
      ));
    }
    final bytes = await doc.save();
    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last, 'to_pdf');
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<File> markdownToPdf({required String filePath}) async {
    final content = await File(filePath).readAsString();
    final doc = widgets.Document();
    final lines = content.split('\n');
    final List<widgets.Widget> contentWidgets = [];
    for (final line in lines) {
      if (line.startsWith('### ')) {
        contentWidgets.add(widgets.Padding(
          padding: widgets.EdgeInsets.only(top: 12),
          child: widgets.Text(line.substring(4),
              style: widgets.TextStyle(
                  fontSize: 14, fontWeight: widgets.FontWeight.bold)),
        ));
      } else if (line.startsWith('## ')) {
        contentWidgets.add(widgets.Padding(
          padding: widgets.EdgeInsets.only(top: 16),
          child: widgets.Text(line.substring(3),
              style: widgets.TextStyle(
                  fontSize: 18, fontWeight: widgets.FontWeight.bold)),
        ));
      } else if (line.startsWith('# ')) {
        contentWidgets.add(widgets.Padding(
          padding: widgets.EdgeInsets.only(top: 20),
          child: widgets.Text(line.substring(2),
              style: widgets.TextStyle(
                  fontSize: 24, fontWeight: widgets.FontWeight.bold)),
        ));
      } else if (line.startsWith('- ')) {
        contentWidgets.add(widgets.Bullet(text: line.substring(2),
            style: widgets.TextStyle(fontSize: 12)));
      } else if (line.trim().isEmpty) {
        contentWidgets.add(widgets.SizedBox(height: 8));
      } else {
        contentWidgets.add(widgets.Paragraph(
          text: line,
          style: widgets.TextStyle(fontSize: 12),
        ));
      }
    }
    doc.addPage(widgets.MultiPage(
      pageFormat: pw.PdfPageFormat.a4,
      build: (context) => contentWidgets,
    ));
    final bytes = await doc.save();
    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last, 'to_pdf');
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<List<Uint8List>> extractImages({
    required String filePath,
  }) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final doc = await pdf.open(source);
    final images = <Uint8List>[];
    await for (final img in doc.extractImages(pages: const PdfPages.all())) {
      images.add(img.data);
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

    final output = MemorySink();
    final pdf2 = Pdf();
    final originalSource = FileSource(File(filePath));
    final editor = await pdf2.edit(originalSource);
    final corner = position == 'top-center'
        ? PdfCorner.topRight
        : PdfCorner.bottomRight;
    for (var i = 0; i < pageCount; i++) {
      final label = '$prefix${startNumber + i}$suffix';
      await editor.addWatermark(
        i,
        label,
        style: const PdfWatermarkStyle(
          fontSize: 10,
          opacity: 1,
          rotation: 0,
          color: PdfColor.black,
        ),
        position: PdfWatermarkPosition.corner(corner),
      );
    }
    await editor.save(output);
    await editor.dispose();
    await pdf2.dispose();
    final bytes = output.takeBytes();
    final outputName = FileService.generateOutputName(
      File(filePath).uri.pathSegments.last, 'numbered');
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<File> pdfToWord({required String filePath}) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final output = MemorySink();
    await pdf.convertTo(source, output, format: PdfDocumentFormat.docx);
    final bytes = output.takeBytes();
    await pdf.dispose();
    final outputName = '${path.basenameWithoutExtension(filePath)}_word.docx';
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<File> pdfToExcel({required String filePath}) async {
    final pdf = Pdf();
    final source = FileSource(File(filePath));
    final output = MemorySink();
    await pdf.convertTo(source, output, format: PdfDocumentFormat.xlsx);
    final bytes = output.takeBytes();
    await pdf.dispose();
    final outputName = '${path.basenameWithoutExtension(filePath)}_excel.xlsx';
    return await FileService.saveOutputFile(fileName: outputName, bytes: bytes);
  }

  static Future<Directory> saveImagesAsFiles(List<Uint8List> images, String baseName) async {
    if (kIsWeb) {
      // Sur le web, créer un Directory fictif
      return Directory('/web-cache/$baseName');
    }
    final outputDir = await FileService.getOutputDirectory();
    if (outputDir == null) throw Exception('Impossible d\'accéder au répertoire de sortie');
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
    final percentage = originalSize == 0 ? 0 : (reduction / originalSize * 100);
    return {
      'originalSize': originalSize,
      'compressedSize': compressedSize,
      'reductionBytes': reduction,
      'reductionPercentage': percentage.toStringAsFixed(1),
    };
  }
}

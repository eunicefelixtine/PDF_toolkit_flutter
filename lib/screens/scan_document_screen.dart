import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import '../services/pdf_manipulation_service.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/empty_state_widget.dart';

class ScanDocumentScreen extends StatefulWidget {
  const ScanDocumentScreen({super.key});

  @override
  State<ScanDocumentScreen> createState() => _ScanDocumentScreenState();
}

class _ScanDocumentScreenState extends State<ScanDocumentScreen> {
  final List<File> _pages = [];
  CameraController? _cameraController;
  bool _isCameraReady = false;
  bool _isProcessing = false;
  bool _isSavingPdf = false;
  FlashMode _flashMode = FlashMode.auto;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;
      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await _cameraController!.initialize();
      if (mounted) setState(() => _isCameraReady = true);
    } catch (e) {
      if (mounted) {
        AppSnackBar.info(context, 'Caméra non disponible: $e');
      }
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _capturePhoto() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;
    setState(() => _isProcessing = true);
    try {
      final file = await _cameraController!.takePicture();
      if (mounted) {
        setState(() => _pages.add(File(file.path)));
      }
    } catch (e) {
      if (mounted) AppSnackBar.error(context, 'Erreur capture: $e');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final picker = ImagePicker();
      final images = await picker.pickMultiImage(imageQuality: 90);
      if (images.isNotEmpty && mounted) {
        setState(() {
          for (final img in images) {
            _pages.add(File(img.path));
          }
        });
        AppSnackBar.success(context, '${images.length} image(s) ajoutée(s)');
      }
    } catch (e) {
      if (mounted) AppSnackBar.error(context, 'Erreur gallery: $e');
    }
  }

  void _toggleFlash() {
    if (_cameraController == null) return;
    final modes = [FlashMode.auto, FlashMode.torch, FlashMode.off];
    final currentIdx = modes.indexOf(_flashMode);
    _flashMode = modes[(currentIdx + 1) % modes.length];
    _cameraController!.setFlashMode(_flashMode);
    setState(() {});
  }

  void _removePage(int index) {
    setState(() => _pages.removeAt(index));
  }

  void _reorderPages(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final item = _pages.removeAt(oldIndex);
      _pages.insert(newIndex, item);
    });
  }

  Future<void> _saveAsPdf() async {
    if (_pages.isEmpty) return;
    setState(() => _isSavingPdf = true);
    try {
      final imagePaths = _pages.map((f) => f.path).toList();
      final pdfFile = await PdfManipulationService.imagesToPdf(
        imagePaths: imagePaths,
      );
      if (mounted) {
        AppSnackBar.shareResult(
          context,
          message: '${_pages.length} pages sauvegardées en PDF',
          filePath: pdfFile.path,
          fileName: 'scan_${DateTime.now().millisecondsSinceEpoch}.pdf',
        );
        setState(() {
          _pages.clear();
        });
      }
    } catch (e) {
      if (mounted) AppSnackBar.error(context, 'Erreur sauvegarde: $e');
    } finally {
      if (mounted) setState(() => _isSavingPdf = false);
    }
  }

  IconData _flashIcon() {
    switch (_flashMode) {
      case FlashMode.torch:
        return Icons.flash_on;
      case FlashMode.off:
        return Icons.flash_off;
      default:
        return Icons.flash_auto;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          if (_pages.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Color(0xFFE3F2FD),
              child: Row(
                children: [
                  Icon(Icons.document_scanner, color: Color(0xFF1565C0)),
                  const SizedBox(width: 8),
                  Text(
                    '${_pages.length} page(s) scannée(s)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1565C0),
                    ),
                  ),
                  const Spacer(),
                  ActionChip(
                    avatar: const Icon(Icons.save, size: 18, color: Colors.white),
                    label: const Text('Sauvegarder PDF'),
                    onPressed: _isSavingPdf ? null : _saveAsPdf,
                    backgroundColor: Color(0xFF1565C0),
                    labelStyle: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _pages.isEmpty
                ? _buildCameraOrEmpty()
                : _buildPagesView(),
          ),
        ],
      ),
      floatingActionButton: _pages.isNotEmpty
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FloatingActionButton.small(
                  heroTag: 'gallery',
                  onPressed: _pickFromGallery,
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.photo_library, color: Color(0xFF1565C0)),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'capture',
                  onPressed: _isProcessing ? null : _capturePhoto,
                  backgroundColor: Color(0xFF1565C0),
                  child: _isProcessing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.camera_alt, color: Colors.white),
                ),
              ],
            )
          : null,
    );
  }

  Widget _buildCameraOrEmpty() {
    if (_isCameraReady && _cameraController != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_cameraController!),
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FloatingActionButton(
                  heroTag: 'gallery_empty',
                  onPressed: _pickFromGallery,
                  backgroundColor: Colors.white.withValues(alpha: 0.9),
                  child: const Icon(Icons.photo_library, color: Color(0xFF1565C0)),
                ),
                const SizedBox(width: 24),
                FloatingActionButton.large(
                  heroTag: 'capture_empty',
                  onPressed: _isProcessing ? null : _capturePhoto,
                  backgroundColor: Color(0xFF1565C0),
                  child: _isProcessing
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.camera_alt, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 24),
                FloatingActionButton(
                  heroTag: 'flash_empty',
                  onPressed: _toggleFlash,
                  backgroundColor: Colors.white.withValues(alpha: 0.9),
                  child: Icon(_flashIcon(), color: Color(0xFF1565C0)),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const EmptyStateWidget(
          icon: Icons.document_scanner,
          title: 'Scanner un document',
          subtitle: 'Capturez des documents\nou importez depuis la galerie',
          iconColor: Color(0xFF1565C0),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _pickFromGallery,
          icon: const Icon(Icons.photo_library),
          label: const Text('Importer depuis la galerie'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _initCamera,
          icon: const Icon(Icons.camera_alt),
          label: const Text('Activer la caméra'),
        ),
      ],
    );
  }

  Widget _buildPagesView() {
    return Column(
      children: [
        Expanded(
          child: ReorderableListView.builder(
            itemCount: _pages.length,
            padding: const EdgeInsets.all(16),
            onReorder: _reorderPages,
            itemBuilder: (context, index) {
              final page = _pages[index];
              return Card(
                key: ValueKey(page.path),
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      page,
                      width: 50,
                      height: 65,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text('Page ${index + 1}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    '${(page.lengthSync() / 1024).toStringAsFixed(0)} Ko',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.delete_outline,
                            color: Colors.red.shade400, size: 20),
                        onPressed: () => _removePage(index),
                      ),
                      const Icon(Icons.drag_handle, color: Colors.grey),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const Divider(height: 1),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickFromGallery,
                  icon: const Icon(Icons.photo_library, size: 18),
                  label: const Text('Galerie'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _isProcessing ? null : _capturePhoto,
                  icon: _isProcessing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.camera_alt, size: 18),
                  label: const Text('Capturer'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

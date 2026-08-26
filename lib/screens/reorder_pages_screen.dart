import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import '../services/pdf_manipulation_service.dart';
import '../widgets/file_picker_widget.dart';
import '../widgets/action_button_widget.dart';
import '../widgets/app_snackbar.dart';

class ReorderPagesScreen extends StatefulWidget {
  const ReorderPagesScreen({super.key});

  @override
  State<ReorderPagesScreen> createState() => _ReorderPagesScreenState();
}

class _ReorderPagesScreenState extends State<ReorderPagesScreen> {
  PlatformFile? _selectedFile;
  bool _isLoading = false;
  bool _isLoadingPages = false;
  int _pageCount = 0;
  List<int> _pageOrder = [];
  List<Uint8List> _pageThumbnails = [];

  Future<void> _loadPages() async {
    if (_selectedFile?.path == null) return;
    setState(() => _isLoadingPages = true);

    try {
      final count = await PdfManipulationService.getPageCount(
        filePath: _selectedFile!.path!,
      );

      final pages = List.generate(count, (i) => i);
      final thumbnails = await PdfManipulationService.renderPages(
        filePath: _selectedFile!.path!,
        pages: pages,
        dpi: 72,
      );

      if (mounted) {
        setState(() {
          _pageCount = count;
          _pageOrder = List.generate(count, (i) => i);
          _pageThumbnails = thumbnails;
        });
      }
    } catch (e) {
      if (mounted) AppSnackBar.error(context, 'Erreur: $e');
    } finally {
      if (mounted) setState(() => _isLoadingPages = false);
    }
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (oldIndex < newIndex) newIndex -= 1;
      final item = _pageOrder.removeAt(oldIndex);
      _pageOrder.insert(newIndex, item);

      final thumb = _pageThumbnails.removeAt(oldIndex);
      _pageThumbnails.insert(newIndex, thumb);
    });
  }

  void _resetOrder() {
    setState(() {
      _pageOrder = List.generate(_pageCount, (i) => i);
      _loadPages();
    });
  }

  void _reverseOrder() {
    setState(() {
      _pageOrder = _pageOrder.reversed.toList();
      _pageThumbnails = _pageThumbnails.reversed.toList();
    });
  }

  Future<void> _saveReordered() async {
    if (kIsWeb) {
      AppSnackBar.info(context, 'La réorganisation n\'est pas disponible sur le web pour le moment');
      return;
    }
    if (_selectedFile?.path == null) return;
    setState(() => _isLoading = true);

    try {
      final result = await PdfManipulationService.reorderPages(
        filePath: _selectedFile!.path!,
        newOrder: _pageOrder,
      );

      if (mounted) {
        AppSnackBar.shareResult(
          context,
          message: 'Pages réorganisées → ${result.path.split('/').last}',
          filePath: result.path,
        );
        setState(() {
          _selectedFile = null;
          _pageOrder.clear();
          _pageThumbnails.clear();
          _pageCount = 0;
        });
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
                _pageOrder.clear();
                _pageThumbnails.clear();
                _pageCount = 0;
              });
              _loadPages();
            },
          ),
          if (_pageCount > 0) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.drag_indicator, color: Color(0xFF64B5F6)),
                const SizedBox(width: 8),
                Text(
                  '$_pageCount pages — glissez pour réorganiser',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _reverseOrder,
                  icon: const Icon(Icons.swap_vert, size: 18),
                  label: const Text('Inverser'),
                ),
                const SizedBox(width: 4),
                TextButton.icon(
                  onPressed: _resetOrder,
                  icon: const Icon(Icons.restart_alt, size: 18),
                  label: const Text('Reset'),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Expanded(
            child: _isLoadingPages
                ? const Center(child: CircularProgressIndicator())
                : _pageOrder.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.reorder,
                                size: 48, color: Colors.grey.shade300),
                            const SizedBox(height: 12),
                            Text('Sélectionnez un PDF pour réorganiser ses pages',
                                style: TextStyle(color: Colors.grey.shade500)),
                          ],
                        ),
                      )
                    : ReorderableListView.builder(
                        onReorder: _onReorder,
                        itemCount: _pageOrder.length,
                        proxyDecorator: (child, index, animation) {
                          return AnimatedBuilder(
                            animation: animation,
                            builder: (context, child) {
                              return Material(
                                elevation: 8,
                                borderRadius: BorderRadius.circular(12),
                                child: child,
                              );
                            },
                            child: child,
                          );
                        },
                        itemBuilder: (context, index) {
                          final pageNum = _pageOrder[index] + 1;
                          return Card(
                            key: ValueKey('page_$pageNum'),
                            margin: const EdgeInsets.symmetric(vertical: 3),
                            child: ListTile(
                              leading: Container(
                                width: 48,
                                height: 64,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: index < _pageThumbnails.length
                                    ? Image.memory(
                                        _pageThumbnails[index],
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          color: Colors.grey.shade100,
                                          child: Center(
                                            child: Text('$pageNum',
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold)),
                                          ),
                                        ),
                                      )
                                    : Container(
                                        color: Colors.grey.shade100,
                                        child: Center(
                                          child: Text('$pageNum',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                              ),
                              title: Text(
                                'Page $pageNum',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                'Position dans le PDF final : ${index + 1}',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey.shade600),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Color(0xFFE3F2FD),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '#${index + 1}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1565C0),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(Icons.drag_handle,
                                      color: Colors.grey.shade400),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
          if (_pageOrder.isNotEmpty) ...[
            const SizedBox(height: 12),
            ActionButtonWidget(
              label: 'Sauvegarder la réorganisation',
              isLoading: _isLoading,
              icon: Icons.save,
              onPressed: _saveReordered,
            ),
          ],
        ],
      ),
    );
  }
}

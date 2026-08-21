import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../services/shared_pdf_service.dart';
import '../widgets/app_snackbar.dart';

class ReceivedPdfsScreen extends StatefulWidget {
  const ReceivedPdfsScreen({super.key});

  @override
  State<ReceivedPdfsScreen> createState() => _ReceivedPdfsScreenState();
}

class _ReceivedPdfsScreenState extends State<ReceivedPdfsScreen> {
  final SharedPdfService _service = SharedPdfService();
  final List<SharedPdfFile> _files = [];

  @override
  void initState() {
    super.initState();
    _files.addAll(_service.getPendingFiles());
    _service.receivedFiles.listen((files) {
      if (mounted) setState(() {
        _files.clear();
        _files.addAll(files);
      });
    });
  }

  void _removeFile(int index) {
    setState(() => _files.removeAt(index));
  }

  void _clearAll() {
    setState(() => _files.clear());
    _service.clearPendingFiles();
  }

  void _shareFile(SharedPdfFile file) {
    Share.shareXFiles([XFile(file.path)]);
  }

  void _openInTool(SharedPdfFile file) {
    AppSnackBar.success(
      context,
      'Ouvrir "${file.name}" dans un outil PDF',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_files.isNotEmpty) ...[
            Row(
              children: [
                Icon(Icons.download_done,
                    color: Colors.green.shade600, size: 20),
                const SizedBox(width: 8),
                Text(
                  '${_files.length} PDF(s) reçu(s)',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _clearAll,
                  icon: const Icon(Icons.delete_sweep, size: 18),
                  label: const Text('Tout effacer'),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          Expanded(
            child: _files.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.deepPurple.withOpacity(0.08),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.file_download_outlined,
                            size: 64,
                            color: Colors.deepPurple.shade200,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Aucun PDF reçu',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                            'Partagez un PDF depuis une autre application\npour le voir apparaître ici',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.open_in_new,
                                      size: 16, color: Colors.blue.shade600),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Comment faire :',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '1. Ouvrez un PDF dans une autre app\n'
                                '2. Appuyez sur « Partager »\n'
                                '3. Sélectionnez « PDF Toolkit »',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.blue.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _files.length,
                    itemBuilder: (context, index) {
                      final file = _files[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.picture_as_pdf,
                                color: Colors.red.shade400, size: 28),
                          ),
                          title: Text(
                            file.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(file.formattedSize),
                              Text(
                                'Reçu ${_formatDate(file.receivedAt)}',
                                style: TextStyle(
                                    fontSize: 11, color: Colors.grey.shade500),
                              ),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'share',
                                child: ListTile(
                                  leading: Icon(Icons.share),
                                  title: Text('Partager'),
                                  dense: true,
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'tool',
                                child: ListTile(
                                  leading: Icon(Icons.build),
                                  title: Text('Outils PDF'),
                                  dense: true,
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: ListTile(
                                  leading:
                                      Icon(Icons.delete, color: Colors.red),
                                  title: Text('Retirer',
                                      style: TextStyle(color: Colors.red)),
                                  dense: true,
                                ),
                              ),
                            ],
                            onSelected: (value) {
                              switch (value) {
                                case 'share':
                                  _shareFile(file);
                                  break;
                                case 'tool':
                                  _openInTool(file);
                                  break;
                                case 'delete':
                                  _removeFile(index);
                                  break;
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'à l\'instant';
    if (diff.inMinutes < 60) return 'il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'il y a ${diff.inHours}h';
    return 'le ${date.day}/${date.month}/${date.year}';
  }
}

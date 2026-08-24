import 'package:flutter/material.dart';
import '../screens/merge_screen.dart';
import '../screens/split_screen.dart';
import '../screens/delete_screen.dart';
import '../screens/rotate_screen.dart';
import '../screens/to_image_screen.dart';
import '../screens/to_pdf_screen.dart';
import '../screens/compress_screen.dart';
import '../screens/text_extract_screen.dart';
import '../screens/extract_images_screen.dart';
import '../screens/add_page_numbers_screen.dart';
import '../screens/convert_to_office_screen.dart';
import '../screens/reorder_pages_screen.dart';
import '../screens/received_pdfs_screen.dart';
import '../screens/scan_document_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? _currentIndex;

  static const Color _navColor = Color(0xFF37474F);
  static const Color _blue = Color(0xFF1565C0);
  static const Color _blueLight = Color(0xFFE3F2FD);

  final List<Widget> _screens = const [
    ScanDocumentScreen(),
    MergeScreen(),
    SplitScreen(),
    DeleteScreen(),
    RotateScreen(),
    ToImageScreen(),
    ToPdfScreen(),
    CompressScreen(),
    TextExtractScreen(),
    ExtractImagesScreen(),
    AddPageNumbersScreen(),
    ConvertToOfficeScreen(),
    ReorderPagesScreen(),
    ReceivedPdfsScreen(),
  ];

  final List<_MenuItem> _menuItems = const [
    _MenuItem(icon: Icons.document_scanner, title: 'Scanner'),
    _MenuItem(icon: Icons.merge_type, title: 'Fusionner'),
    _MenuItem(icon: Icons.content_cut, title: 'Découper'),
    _MenuItem(icon: Icons.delete_sweep, title: 'Supprimer'),
    _MenuItem(icon: Icons.rotate_right, title: 'Pivoter'),
    _MenuItem(icon: Icons.image, title: 'PDF → Images'),
    _MenuItem(icon: Icons.picture_as_pdf, title: 'Fichier → PDF'),
    _MenuItem(icon: Icons.compress, title: 'Compresser'),
    _MenuItem(icon: Icons.text_snippet, title: 'Extraire texte'),
    _MenuItem(icon: Icons.image_outlined, title: 'Extraire images'),
    _MenuItem(icon: Icons.format_list_numbered, title: 'Numéroter'),
    _MenuItem(icon: Icons.description, title: 'PDF → Office'),
    _MenuItem(icon: Icons.reorder, title: 'Réorganiser'),
    _MenuItem(icon: Icons.download_done, title: 'PDFs reçus'),
  ];

  @override
  Widget build(BuildContext context) {
    if (_currentIndex != null) return _buildOperationView();
    return _buildHomeGrid();
  }

  Widget _buildHomeGrid() {
    return Scaffold(
      backgroundColor: const Color(0xFFE0E0E0),
      appBar: AppBar(
        title: const Text('FelixPDFtoolkit'),
        centerTitle: true,
        backgroundColor: _navColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showAboutDialog(context),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          const int totalItems = 14;
          const int spacing = 10;
          const int padding = 8;
          final double availW = constraints.maxWidth - padding * 2;
          final double availH = constraints.maxHeight - padding * 2;

          int cols = 4;
          int rows = (totalItems / cols).ceil();
          double cardW = (availW - (cols - 1) * spacing) / cols;
          double cardH = (availH - (rows - 1) * spacing) / rows;
          double aspect = cardW / cardH;

          if (aspect < 0.3) aspect = 0.3;

          return Padding(
            padding: EdgeInsets.all(padding.toDouble()),
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: spacing.toDouble(),
                mainAxisSpacing: spacing.toDouble(),
                childAspectRatio: aspect,
              ),
              itemCount: totalItems,
              itemBuilder: (context, index) => _buildGridCard(_menuItems[index]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGridCard(_MenuItem item) {
    return Material(
      color: Colors.white,
      elevation: 1,
      child: InkWell(
        onTap: () => setState(() => _currentIndex = _menuItems.indexOf(item)),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, size: 24, color: _navColor),
              const SizedBox(height: 6),
              Text(
                item.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                  color: _navColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOperationView() {
    return Scaffold(
      appBar: AppBar(
        title: Text(_menuItems[_currentIndex!].title),
        centerTitle: true,
        backgroundColor: _navColor,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() => _currentIndex = null),
        ),
      ),
      drawer: _buildDrawer(),
      body: _screens[_currentIndex!],
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: _navColor,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.picture_as_pdf, size: 36, color: Colors.white),
                  SizedBox(height: 12),
                  Text(
                    'FelixPDFtoolkit',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Choisir une opération',
                    style: TextStyle(fontSize: 13, color: Colors.white70),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _menuItems.length,
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemBuilder: (context, index) {
                  final item = _menuItems[index];
                  final isSelected = _currentIndex == index;

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                    color: isSelected ? _blueLight : Colors.transparent,
                    child: ListTile(
                      leading: Icon(
                        item.icon,
                        color: isSelected ? _blue : Colors.grey.shade600,
                        size: 22,
                      ),
                      title: Text(
                        item.title,
                        style: TextStyle(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          fontSize: 14,
                          color: isSelected ? _blue : Colors.grey.shade800,
                        ),
                      ),
                      dense: true,
                      onTap: () {
                        setState(() => _currentIndex = index);
                        Navigator.pop(context);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: const RoundedRectangleBorder(),
        backgroundColor: Colors.white,
        title: const Text('FelixPDFtoolkit'),
        content: const Text(
          'Application de manipulation de fichiers PDF.\n\n'
          '• Scanner des documents\n'
          '• Fusionner / Découper / Supprimer\n'
          '• Pivoter / Réorganiser\n'
          '• Convertir en images, Word, Excel\n'
          '• Compresser / Extraire texte et images\n'
          '• Numéroter les pages\n'
          '• Recevoir des PDFs depuis d\'autres apps',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer', style: TextStyle(color: _navColor)),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;

  const _MenuItem({required this.icon, required this.title});
}

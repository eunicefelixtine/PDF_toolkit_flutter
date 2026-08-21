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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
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
    _MenuItem(
      icon: Icons.merge_type,
      title: 'Fusionner',
      subtitle: 'Combiner plusieurs PDFs en un seul',
      color: Colors.blue,
    ),
    _MenuItem(
      icon: Icons.content_cut,
      title: 'Découper',
      subtitle: 'Extraire des pages spécifiques',
      color: Colors.orange,
    ),
    _MenuItem(
      icon: Icons.delete_sweep,
      title: 'Supprimer',
      subtitle: 'Supprimer des pages par plages',
      color: Colors.red,
    ),
    _MenuItem(
      icon: Icons.rotate_right,
      title: 'Pivoter',
      subtitle: 'Rotation de 90°, 180° ou 270°',
      color: Colors.teal,
    ),
    _MenuItem(
      icon: Icons.image,
      title: 'Convertir en image',
      subtitle: 'Exporter en JPEG ou PNG (72/150/300 DPI)',
      color: Colors.purple,
    ),
    _MenuItem(
      icon: Icons.picture_as_pdf,
      title: 'Convertir en PDF',
      subtitle: 'Images, TXT, Markdown, CSV, DOCX → PDF',
      color: Colors.indigo,
    ),
    _MenuItem(
      icon: Icons.compress,
      title: 'Compresser',
      subtitle: 'Réduire la taille d\'un PDF',
      color: Colors.green,
    ),
    _MenuItem(
      icon: Icons.text_snippet,
      title: 'Extraire texte',
      subtitle: 'Récupérer le texte brut d\'un document',
      color: Colors.brown,
    ),
    _MenuItem(
      icon: Icons.image_outlined,
      title: 'Extraire images',
      subtitle: 'Récupérer les images d\'un PDF',
      color: Colors.cyan,
    ),
    _MenuItem(
      icon: Icons.format_list_numbered,
      title: 'Numéroter les pages',
      subtitle: 'Ajouter des numéros de page',
      color: Colors.amber,
    ),
    _MenuItem(
      icon: Icons.convert_to_office,
      title: 'PDF → Word/Excel',
      subtitle: 'Convertir un PDF en DOCX ou XLSX',
      color: Colors.blueGrey,
    ),
    _MenuItem(
      icon: Icons.reorder,
      title: 'Réorganiser',
      subtitle: 'Glisser-déposer pour réordonner les pages',
      color: Colors.pink,
    ),
    _MenuItem(
      icon: Icons.download_done,
      title: 'PDFs reçus',
      subtitle: 'Voir les PDF partagés depuis d\'autres apps',
      color: Colors.teal,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final currentColor = _menuItems[_currentIndex].color;

    return Scaffold(
      appBar: AppBar(
        title: Text(_menuItems[_currentIndex].title),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showAboutDialog(context),
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.05, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          );
        },
        child: _screens[_currentIndex],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            _buildDrawerHeader(context),
            Expanded(
              child: ListView.builder(
                itemCount: _menuItems.length,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                itemBuilder: (context, index) {
                  final item = _menuItems[index];
                  final isSelected = _currentIndex == index;

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          setState(() => _currentIndex = index);
                          Navigator.pop(context);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: isSelected
                                ? item.color.withOpacity(0.15)
                                : Colors.transparent,
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? item.color.withOpacity(0.2)
                                      : item.color.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  item.icon,
                                  color: isSelected
                                      ? item.color
                                      : item.color.withOpacity(0.6),
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: TextStyle(
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                        fontSize: 15,
                                        color: isSelected
                                            ? item.color
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.subtitle,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                Icon(
                                  Icons.arrow_forward_ios,
                                  size: 14,
                                  color: item.color,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(indent: 16, endIndent: 16),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.info_outline, color: Colors.grey.shade600),
                ),
                title: const Text('À propos'),
                onTap: () {
                  Navigator.pop(context);
                  _showAboutDialog(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.deepPurple,
            Colors.deepPurple.shade700,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.picture_as_pdf,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'PDF Toolkit',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Manipulez vos fichiers PDF',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'PDF Toolkit',
      applicationVersion: '1.0.0+1',
      applicationIcon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.deepPurple.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.picture_as_pdf,
          size: 36,
          color: Colors.deepPurple,
        ),
      ),
      children: [
        const Text(
          'Application de manipulation de fichiers PDF.',
        ),
        const SizedBox(height: 16),
        Text(
          'Fonctionnalités :\n'
          '• Fusion de PDFs\n'
          '• Découpage de pages\n'
          '• Suppression de pages\n'
          '• Rotation\n'
          '• Conversion en images\n'
          '• Conversion de fichiers en PDF\n'
          '• Compression\n'
          '• Extraction de texte\n'
          '• Extraction d\'images\n'
          '• Numérotation des pages\n'
          '• Conversion PDF → Word/Excel\n'
          '• Réorganisation des pages\n'
          '• Réception de PDFs depuis d\'autres apps',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });
}

# FelixPDFtoolkit

Application Flutter mobile et desktop de manipulation de fichiers PDF.

## Fonctionnalites

| Outil | Description |
|-------|-------------|
| Scanner | Scanner des documents avec la camera ou la galerie |
| Fusionner | Combiner plusieurs PDF en un seul |
| Decouper | Extraire des pages d'un PDF |
| Supprimer | Retirer des pages d'un PDF |
| Pivoter | Tourner les pages (90/180/270 degres) |
| PDF vers Images | Convertir chaque page en image PNG |
| Fichiers vers PDF | Convertir TXT, CSV, MD, DOCX, images en PDF |
| Compression | Reduire la taille d'un PDF avec stats |
| Extraire le texte | Recuperer le texte d'un PDF avec copie/export |
| Extraire les images | Recuperer toutes les images d'un PDF |
| Numerotation | Ajouter des numeros de pages (position/prefixe/suffixe) |
| PDF vers Word/Excel | Convertir en DOCX ou XLSX |
| Reorganiser | Glisser-deposer pour changer l'ordre des pages |
| PDFs recus | Recevoir des PDF partages depuis d'autres applications |

## Depuis GitHub

```bash
# Cloner le depot
git clone https://github.com/eunicefelixtine/PDF_toolkit_flutter.git

# Entrer dans le dossier
cd PDF_toolkit_flutter

# Installer Flutter (si pas encore installe)
# https://docs.flutter.dev/get-started/install

# Installer les dependances
flutter pub get

# Lancer l'application
flutter run
```

## Build

```bash
# Build APK release (Android)
flutter build apk --release

# Build APK debug (Android, plus leger)
flutter build apk --debug

# Build pour Linux
flutter build linux

# Build pour le web
flutter build web
```

L'APK sera genere dans `build/app/outputs/flutter-apk/app-release.apk`.

## Structure du projet

```
lib/
  main.dart                          # Point d'entree + theme Material 3
  screens/
    home_screen.dart                 # Page d'accueil grille + drawer
    scan_document_screen.dart        # Scanner avec camera/galerie
    merge_screen.dart                # Fusionner des PDFs
    split_screen.dart                # Decouper un PDF
    delete_screen.dart               # Supprimer des pages
    rotate_screen.dart               # Pivoter des pages
    to_image_screen.dart             # PDF vers images
    to_pdf_screen.dart               # Fichiers vers PDF (multi-images)
    compress_screen.dart             # Compression
    text_extract_screen.dart         # Extraction de texte
    extract_images_screen.dart       # Extraction d'images
    add_page_numbers_screen.dart     # Numerotation
    convert_to_office_screen.dart    # PDF vers Word/Excel
    reorder_pages_screen.dart        # Reorganisation drag-and-drop
    received_pdfs_screen.dart        # PDFs recus depuis d'autres apps
  services/
    pdf_manipulation_service.dart    # Wrapper des operations PDF
    file_service.dart                # Selection/sauvegarde de fichiers
    shared_pdf_service.dart          # Gestion des PDFs recus
  widgets/
    app_snackbar.dart                # Snackbars succes/erreur/info
    pdf_thumbnail.dart               # Miniature de page PDF
    file_picker_widget.dart          # Widget de selection de fichier
    action_button_widget.dart        # Bouton d'action avec loading
    empty_state_widget.dart          # Etat vide reutilisable
```

## Technologies

- **Flutter** 3.47.1 (stable)
- **Dart** 3.13.1
- **Material Design 3** avec theme clair
- **pdf_manipulator** pour la manipulation native
- **pdf** (dart) pour la generation de documents
- **camera** pour le scan de documents
- **image_picker** pour l'import depuis la galerie


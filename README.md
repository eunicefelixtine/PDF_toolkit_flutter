# PDF Toolkit

Application Flutter mobile et desktop de manipulation de fichiers PDF.

## Fonctionnalites

| Outil | Description |
|-------|-------------|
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

## Installation

```bash
# Installer les dependances
flutter pub get

# Lancer sur Linux
flutter run -d linux

# Lancer dans le navigateur
flutter run -d chrome

# Lancer sur un appareil connecte en USB
flutter run
```

## Dependances

| Package | Version | Role |
|---------|---------|------|
| pdf_manipulator | ^4.1.0 | Manipulation PDF (fusion, decoupe, rotation, etc.) |
| pdf | ^3.13.0 | Generation de PDF (texte, CSV, Markdown) |
| pdfx | ^2.6.0 | Affichage des thumbnails PDF |
| printing | ^5.15.0 | Impression et apercu PDF |
| file_picker | ^8.0.0 | Selection de fichiers |
| share_plus | ^10.0.0 | Partage de fichiers |
| path_provider | ^2.1.2 | Acces aux repertoires |
| path | ^1.9.0 | Manipulation de chemins |
| receive_sharing_intent | ^1.8.0 | Reception de PDFs depuis d'autres apps |

## Structure du projet

```
lib/
  main.dart                          # Point d'entree + theme Material 3
  screens/
    home_screen.dart                 # Navigation drawer + 13 ecrans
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
- **Material Design 3** avec theme light et dark
- **pdf_manipulator** pour la manipulation native
- **pdf** (dart) pour la generation de documents

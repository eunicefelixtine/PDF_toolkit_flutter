import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ResultDisplayWidget extends StatelessWidget {
  final String? text;
  final String? title;
  final bool showCopyButton;
  final bool showShareButton;
  final VoidCallback? onShare;

  const ResultDisplayWidget({
    super.key,
    this.text,
    this.title,
    this.showCopyButton = true,
    this.showShareButton = false,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 150),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey.shade50,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.description, size: 18, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title!,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                  if (showCopyButton && text != null && text!.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.copy, size: 18),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: text!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Texte copié dans le presse-papier'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      tooltip: 'Copier',
                    ),
                  if (showShareButton && onShare != null)
                    IconButton(
                      icon: const Icon(Icons.share, size: 18),
                      onPressed: onShare,
                      tooltip: 'Partager',
                    ),
                ],
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: SelectableText(
                text?.isNotEmpty == true
                    ? text!
                    : 'Le résultat s\'affichera ici.',
                style: TextStyle(
                  color: text?.isNotEmpty == true ? Colors.black87 : Colors.grey,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

enum SnackBarType { success, error, info }

class AppSnackBar {
  static void show(
    BuildContext context, {
    required String message,
    SnackBarType type = SnackBarType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
  }) {
    final config = _getConfig(type);

    final snackBar = SnackBar(
      content: Row(
        children: [
          Icon(config.icon, color: Colors.white, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      backgroundColor: config.color,
      duration: duration,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      action: actionLabel != null
          ? SnackBarAction(
              label: actionLabel,
              textColor: Colors.white,
              onPressed: onAction ?? () {},
            )
          : null,
    );

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static void success(BuildContext context, String message,
      {String? actionLabel, VoidCallback? onAction}) {
    show(context,
        message: message,
        type: SnackBarType.success,
        actionLabel: actionLabel,
        onAction: onAction);
  }

  static void error(BuildContext context, String message) {
    show(context, message: message, type: SnackBarType.error);
  }

  static void info(BuildContext context, String message) {
    show(context, message: message, type: SnackBarType.info);
  }

  static void shareResult(
    BuildContext context, {
    required String message,
    required String filePath,
    String fileName = 'Partager',
  }) {
    show(
      context,
      message: message,
      type: SnackBarType.success,
      duration: const Duration(seconds: 5),
      actionLabel: fileName,
      onAction: () => Share.shareXFiles([XFile(filePath)]),
    );
  }

  static _SnackBarConfig _getConfig(SnackBarType type) {
    switch (type) {
      case SnackBarType.success:
        return _SnackBarConfig(
          color: Colors.green.shade700,
          icon: Icons.check_circle_outline,
        );
      case SnackBarType.error:
        return _SnackBarConfig(
          color: Colors.red.shade700,
          icon: Icons.error_outline,
        );
      case SnackBarType.info:
        return _SnackBarConfig(
          color: Colors.deepPurple.shade700,
          icon: Icons.info_outline,
        );
    }
  }
}

class _SnackBarConfig {
  final Color color;
  final IconData icon;

  const _SnackBarConfig({required this.color, required this.icon});
}

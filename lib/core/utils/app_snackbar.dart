import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/core/constants/app_colors.dart';

enum AppSnackbarType { info, success, warning, error }

/// Modern floating snackbar helper used consistently across buyer and merchant screens.
abstract final class AppSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    AppSnackbarType type = AppSnackbarType.info,
    Duration duration = const Duration(milliseconds: 2600),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    final style = _styleFor(type);

    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: style.background,
        elevation: 2,
        duration: duration,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: Row(
          children: [
            Icon(style.icon, size: 18, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
        action: actionLabel != null && onAction != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: Colors.white,
                onPressed: onAction,
              )
            : null,
      ),
    );
  }

  static void clear(BuildContext context) {
    ScaffoldMessenger.of(context).clearSnackBars();
  }

  static ({Color background, IconData icon}) _styleFor(AppSnackbarType type) {
    switch (type) {
      case AppSnackbarType.success:
        return (
          background: AppColors.primaryAction,
          icon: Icons.check_circle_outline,
        );
      case AppSnackbarType.warning:
        return (
          background: AppColors.statusWarning,
          icon: Icons.warning_amber_rounded,
        );
      case AppSnackbarType.error:
        return (
          background: AppColors.statusDanger,
          icon: Icons.error_outline,
        );
      case AppSnackbarType.info:
        return (
          background: AppColors.textPrimary,
          icon: Icons.info_outline,
        );
    }
  }
}

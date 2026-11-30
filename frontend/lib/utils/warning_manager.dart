import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_theme.dart';

class WarningManager {
  static void _showPremiumToast({
    required BuildContext context,
    required String message,
    required IconData icon,
    required Color color,
    required Duration duration,
    bool isError = false,
  }) {
    if (isError) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.mediumImpact();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        behavior: SnackBarBehavior.floating,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.only(bottom: 24, left: 16, right: 16),
        duration: duration,
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
            border: Border.all(color: color.withValues(alpha: 0.2), width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: Colors.grey.shade900,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void showGlobalAlert(BuildContext context, String message) {
    _showPremiumToast(
      context: context,
      message: message,
      icon: Icons.warning_rounded,
      color: AppTheme.danger,
      duration: const Duration(seconds: 4),
      isError: true,
    );
  }

  static void showCategoryAlert(BuildContext context, String message) {
    _showPremiumToast(
      context: context,
      message: message,
      icon: Icons.error_outline_rounded,
      color: AppTheme.warning,
      duration: const Duration(seconds: 3),
      isError: true,
    );
  }

  static void showTip(BuildContext context, String message) {
    _showPremiumToast(
      context: context,
      message: message,
      icon: Icons.lightbulb_rounded,
      color: AppTheme.accent,
      duration: const Duration(seconds: 5),
    );
  }

  static void showSuccess(BuildContext context, String message) {
    _showPremiumToast(
      context: context,
      message: message,
      icon: Icons.check_circle_rounded,
      color: AppTheme.success,
      duration: const Duration(seconds: 2),
    );
  }
}

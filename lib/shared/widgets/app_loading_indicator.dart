import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:flutter/material.dart';

class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({
    super.key,
    this.size = AppValues.iconXl,
    this.message,
  });

  final double size;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: const CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: AppValues.spaceMd),
              Text(
                message!,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppValues.fontBody,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// State kosong/error standar, dipakai bareng-bareng sama AppLoadingIndicator
/// biar 3 kondisi (loading/empty/error) konsisten tampilannya di seluruh app.
class AppStateMessage extends StatelessWidget {
  const AppStateMessage({
    super.key,
    required this.message,
    this.icon = Icons.info_outline,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppValues.spaceXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: AppValues.iconXl * 1.5,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppValues.spaceMd),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppValues.fontBodyLg,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppValues.spaceMd),
              TextButton(
                onPressed: onAction,
                child: Text(
                  actionLabel!,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

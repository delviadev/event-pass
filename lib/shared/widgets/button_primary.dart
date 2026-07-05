import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:flutter/material.dart';

class ButtonPrimary extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double width;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool isLoading;

  const ButtonPrimary({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.width = double.infinity,
    this.backgroundColor,
    this.foregroundColor,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? AppColors.primary;
    final fgColor = foregroundColor ?? AppColors.textOnPrimary;

    return SizedBox(
      width: width,
      height: AppValues.buttonHeight,
      child: ElevatedButton(
        // isLoading disable tombol juga, biar gak bisa di-tap dobel
        // selagi proses async (misal validasi kuota) masih jalan.
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppValues.radiusSm),
          ),
          elevation: AppValues.elevationSm,
          disabledBackgroundColor: bgColor.withOpacity(0.5),
          disabledForegroundColor: fgColor.withOpacity(0.8),
        ),
        child:
            isLoading
                ? SizedBox(
                  width: AppValues.iconMd,
                  height: AppValues.iconMd,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: fgColor,
                  ),
                )
                : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      text,
                      style: const TextStyle(
                        fontSize: AppValues.fontBodyLg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (icon != null) ...[
                      const SizedBox(width: AppValues.spaceXs),
                      Icon(icon, size: AppValues.iconMd),
                    ],
                  ],
                ),
      ),
    );
  }
}

import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:flutter/material.dart';

class CustomOutlinedButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Widget? leading;
  final double width;

  const CustomOutlinedButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.leading,
    this.width = double.infinity,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: AppValues.buttonHeight,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: AppColors.borderStrong),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppValues.radiusSm),
          ),
          foregroundColor: AppColors.textPrimary,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppValues.spaceXs),
            ],
            Text(
              text,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppValues.fontBody,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

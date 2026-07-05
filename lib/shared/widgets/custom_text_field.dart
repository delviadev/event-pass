import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String? label;
  final String? hintText;
  final TextInputType keyboardType;
  final bool obscureText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final TextEditingController? controller;
  final Widget? labelAction;

  const CustomTextField({
    super.key,
    this.label,
    this.hintText,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.controller,
    this.labelAction,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label!,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppValues.fontBody,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (labelAction != null) labelAction!,
            ],
          ),
          const SizedBox(height: AppValues.spaceXs),
        ],
        SizedBox(
          height: AppValues.inputHeight,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscureText,
            style: const TextStyle(
              fontSize: AppValues.fontBody,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(color: AppColors.textMuted),
              prefixIcon:
                  prefixIcon != null
                      ? Icon(
                        prefixIcon,
                        color: AppColors.textMuted,
                        size: AppValues.iconMd,
                      )
                      : null,
              suffixIcon: suffixIcon,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 0,
                horizontal: AppValues.spaceMd,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppValues.radiusSm),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppValues.radiusSm),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppValues.radiusSm),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: AppValues.borderMedium,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

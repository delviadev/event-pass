import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_text_styles.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:flutter/material.dart';

class TicketCardItem extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String date;
  final String location;
  final String qrData;
  final VoidCallback onTap;

  const TicketCardItem({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.date,
    required this.location,
    required this.qrData,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppValues.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppValues.radiusLg),
        border: Border.all(color: AppColors.border.withOpacity(0.5)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppValues.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppValues.spaceMd),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppValues.radiusMd),
                child: Image.network(
                  imageUrl,
                  height: 80,
                  width: 80,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (context, error, stackTrace) => Container(
                        height: 80,
                        width: 80,
                        color: AppColors.infoBg,
                        child: const Icon(
                          Icons.broken_image,
                          color: AppColors.primaryDark,
                        ),
                      ),
                ),
              ),
              const SizedBox(width: AppValues.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.bodyLgSemiBold),
                    const SizedBox(height: 4),
                    Text(
                      "Purchase Date: $date",
                      style: AppTextStyles.bodySecondary,
                    ),
                    const SizedBox(height: 4),
                    Text(location, style: AppTextStyles.captionMuted),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

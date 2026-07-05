import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_text_styles.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:flutter/material.dart';

class EventCardItem extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String location;
  final String month;
  final String date;
  final String price;
  final bool isFavorite;
  final bool isOngoing;
  final String category;
  final String? statusBadgeText;
  final Color? statusBadgeColor;
  final Widget? footerLeft;
  final VoidCallback? onTap;

  const EventCardItem({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.location,
    required this.month,
    required this.date,
    required this.price,
    required this.category,
    this.isOngoing = false,
    this.isFavorite = false,
    this.statusBadgeText,
    this.statusBadgeColor,
    this.footerLeft,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppValues.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppValues.radiusLg),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: AppValues.elevationLg,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppValues.radiusLg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppValues.radiusLg),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppValues.radiusLg),
                    ),
                    child: Image.network(
                      imageUrl,
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (context, error, stackTrace) => Container(
                            height: 160,
                            color: AppColors.border,
                            child: const Icon(
                              Icons.image_not_supported,
                              color: AppColors.textMuted,
                            ),
                          ),
                    ),
                  ),

                  Positioned(
                    top: AppValues.spaceMd,
                    right: AppValues.spaceMd,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppValues.spaceSm,
                        vertical: AppValues.spaceXxs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(AppValues.radiusSm),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.shadow,
                            blurRadius: AppValues.elevationSm,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            month,
                            style: AppTextStyles.captionSemiBold.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            date,
                            style: AppTextStyles.bodyLgSemiBold.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (statusBadgeText != null && statusBadgeColor != null)
                    Positioned(
                      bottom: AppValues.spaceMd,
                      left: AppValues.spaceMd,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppValues.spaceMd,
                          vertical: AppValues.spaceXs,
                        ),
                        decoration: BoxDecoration(
                          color: statusBadgeColor,
                          borderRadius: BorderRadius.circular(
                            AppValues.radiusFull,
                          ),
                        ),
                        child: Text(
                          statusBadgeText!,
                          style: AppTextStyles.captionSemiBold.copyWith(
                            color: AppColors.textOnPrimary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(AppValues.spaceMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: AppTextStyles.bodyLgSemiBold,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppValues.spaceSm),
                        Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color:
                              isFavorite
                                  ? AppColors.error
                                  : AppColors.textSecondary,
                          size: AppValues.iconLg,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppValues.spaceXs),

                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.textSecondary,
                          size: AppValues.iconSm,
                        ),
                        const SizedBox(width: AppValues.spaceXxs),
                        Expanded(
                          child: Text(
                            location,
                            style: AppTextStyles.bodySecondary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppValues.spaceMd),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: AppValues.spaceXs,
                            runSpacing: AppValues.spaceXs,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppValues.spaceXs,
                                  vertical: AppValues.spaceXxs,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceAlt,
                                  borderRadius: BorderRadius.circular(
                                    AppValues.radiusSm,
                                  ),
                                ),
                                child: Text(
                                  category,
                                  style: AppTextStyles.captionSemiBold.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppValues.spaceXs,
                                  vertical: AppValues.spaceXxs,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      isOngoing
                                          ? AppColors.successBg
                                          : AppColors.warningBg,
                                  borderRadius: BorderRadius.circular(
                                    AppValues.radiusSm,
                                  ),
                                ),
                                child: Text(
                                  isOngoing ? "Ongoing" : "Upcoming",
                                  style: AppTextStyles.captionSemiBold.copyWith(
                                    color:
                                        isOngoing
                                            ? AppColors.success
                                            : AppColors.warning,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              "Starting from",
                              style: AppTextStyles.captionMuted,
                            ),
                            Text(
                              price,
                              style: AppTextStyles.title.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    if (footerLeft != null) ...[
                      const SizedBox(height: AppValues.spaceLg),
                      const Divider(color: AppColors.border, height: 1),
                      const SizedBox(height: AppValues.spaceMd),
                      footerLeft!,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? leading;
  final Widget? title;
  final List<Widget>? actions;
  final bool centerTitle;
  final Color? backgroundColor;

  const CustomAppBar({
    super.key,
    this.leading,
    this.title,
    this.actions,
    this.centerTitle = false,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor ?? AppColors.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      leading: leading,
      title: title,
      centerTitle: centerTitle,
      iconTheme: const IconThemeData(
        color: AppColors.textPrimary,
        size: AppValues.iconLg,
      ),
      actions:
          actions != null
              ? [...actions!, const SizedBox(width: AppValues.spaceXs)]
              : null,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(AppValues.appBarHeight);
}

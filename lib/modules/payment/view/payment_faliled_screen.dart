import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_text_styles.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:event_pass/modules/event/model/event_model.dart';
import 'package:event_pass/modules/payment/view/payment_success_screen.dart';
import 'package:event_pass/shared/widgets/button_primary.dart';
import 'package:event_pass/shared/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';

class PaymentFailedScreen extends StatelessWidget {
  final EventModel event;
  final int ticketQuantity;
  final double subtotal;
  final double totalAmount;

  const PaymentFailedScreen({
    super.key,
    required this.event,
    required this.ticketQuantity,
    required this.subtotal,
    required this.totalAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: CustomAppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "EventPass",
          style: AppTextStyles.title.copyWith(
            color: AppColors.primaryDark,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: AppColors.textPrimary),
            onPressed: () {
              // TODO: Aksi ke halaman Bantuan/Support
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppValues.spaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: AppValues.spaceXl),

              Container(
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline,
                  color: AppColors.error,
                  size: 60,
                ),
              ),
              const SizedBox(height: AppValues.spaceLg),

              Text(
                "Payment Failed",
                style: AppTextStyles.title.copyWith(
                  fontSize: 24,
                  color: AppColors.error,
                ),
              ),
              const SizedBox(height: AppValues.spaceXs),
              Text(
                "We couldn't process your payment.\nPlease check your connection or payment method.",
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: AppValues.spaceXl),

              buildTransactionSummary(),

              const SizedBox(height: AppValues.spaceXl),

              ButtonPrimary(
                text: "Try Again",
                icon: Icons.refresh,
                backgroundColor: AppColors.primaryDark,
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: AppValues.spaceMd),

              SizedBox(
                width: double.infinity,
                height: AppValues.buttonHeight,
                child: OutlinedButton(
                  onPressed: () {
                    // TODO: Arahkan user kembali ke HomeScreen awal
                    // Navigator.pushAndRemoveUntil(
                    //   context,
                    //   MaterialPageRoute(builder: (context) => const HomeScreen()),
                    //   (route) => false
                    // );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppValues.radiusSm),
                    ),
                  ),
                  child: Text(
                    "Back to Home",
                    style: AppTextStyles.bodyLgSemiBold,
                  ),
                ),
              ),

              const SizedBox(height: AppValues.spaceLg),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTransactionSummary() {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppValues.radiusLg),
            border: Border.all(color: AppColors.error.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow.withOpacity(0.05),
                blurRadius: AppValues.elevationMd,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppValues.spaceLg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "TRANSACTION STATUS",
                      style: AppTextStyles.captionSemiBold.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppValues.spaceSm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppValues.radiusSm),
                      ),
                      child: Text(
                        "FAILED",
                        style: AppTextStyles.captionSemiBold.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: AppColors.border, height: 1),

              Padding(
                padding: const EdgeInsets.all(AppValues.spaceLg),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppValues.radiusMd),
                      child: Image.network(
                        event.imageUrl,
                        height: 60,
                        width: 60,
                        fit: BoxFit.cover,
                        color: Colors.white.withOpacity(0.8),
                        colorBlendMode: BlendMode.modulate,
                      ),
                    ),
                    const SizedBox(width: AppValues.spaceMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.title,
                            style: AppTextStyles.bodyLgSemiBold.copyWith(
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppValues.spaceXs),
                          Text(
                            "${ticketQuantity}x Premium Admission",
                            style: AppTextStyles.bodySecondary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppValues.spaceXs,
                ),
                child: CustomPaint(
                  size: const Size(double.infinity, 1),
                  painter: DashedLinePainter(),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(AppValues.spaceLg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Amount Attempted",
                      style: AppTextStyles.bodyLgSemiBold,
                    ),
                    Text(
                      "\$${totalAmount.toStringAsFixed(2)}",
                      style: AppTextStyles.title.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        Positioned(
          left: -12,
          top: 153,
          child: Container(
            height: 24,
            width: 24,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.error.withOpacity(0.3)),
            ),
          ),
        ),

        Positioned(
          right: -12,
          top: 153,
          child: Container(
            height: 24,
            width: 24,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.error.withOpacity(0.3)),
            ),
          ),
        ),
      ],
    );
  }
}

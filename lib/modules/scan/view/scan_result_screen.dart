import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_text_styles.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:event_pass/shared/widgets/button_primary.dart';
import 'package:event_pass/shared/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';

class ScanResultScreen extends StatelessWidget {
  const ScanResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: CustomAppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "EventPass",
          style: AppTextStyles.title.copyWith(color: AppColors.primaryDark),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.primaryDark),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Bagian Atas: Background Success & Status Valid
                  Container(
                    width: double.infinity,
                    color:
                        AppColors
                            .success, // Menggunakan warna success dari sistem
                    padding: const EdgeInsets.only(top: 40, bottom: 60),
                    child: Column(
                      children: [
                        // Lingkaran Centang
                        Container(
                          height: 140,
                          width: 140,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(
                              0.2,
                            ), // Menggunakan opacity agar lebih menyatu
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Container(
                            height: 90,
                            width: 90,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 8),
                            ),
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 60,
                              weight: 900,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          "VALID TICKET",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "ACCESS GRANTED  •  GENERAL ENTRY",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.0,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bagian Bawah: Card Detail Tiket
                  Transform.translate(
                    offset: const Offset(0, -30),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppValues.spaceLg,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(
                            AppValues.radiusLg,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadow.withOpacity(0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Event Name
                            Padding(
                              padding: const EdgeInsets.all(AppValues.spaceLg),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "EVENT NAME",
                                          style: AppTextStyles.captionMuted
                                              .copyWith(letterSpacing: 1.0),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "Midnight Pulse: Electronic Festival",
                                          style: AppTextStyles.bodyLgSemiBold
                                              .copyWith(
                                                color: AppColors.primaryDark,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppValues.spaceMd),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.infoBg,
                                      borderRadius: BorderRadius.circular(
                                        AppValues.radiusMd,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.confirmation_num_outlined,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const Divider(height: 1, color: AppColors.border),

                            // 2. Info Grid
                            Padding(
                              padding: const EdgeInsets.all(AppValues.spaceLg),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildInfoItem(
                                          "ATTENDEE",
                                          "Jordan Smith",
                                        ),
                                      ),
                                      Expanded(
                                        child: _buildInfoItem(
                                          "TICKET TYPE",
                                          "VIP Pass",
                                          valueColor:
                                              AppColors
                                                  .success, // Warna success untuk VIP
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppValues.spaceLg),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildInfoItem(
                                          "ROW / SEAT",
                                          "A / 42",
                                        ),
                                      ),
                                      Expanded(
                                        child: _buildInfoItem(
                                          "SCAN ID",
                                          "EP-9982-XS",
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // 3. Tear Line
                            _buildTearLine(),

                            // 4. Scan Time & Verified Pill
                            Padding(
                              padding: const EdgeInsets.all(AppValues.spaceLg),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "SCANNED AT",
                                          style: AppTextStyles.captionMuted
                                              .copyWith(letterSpacing: 1.0),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "19:42:05 — Gate B",
                                          style: AppTextStyles.bodySemiBold
                                              .copyWith(
                                                fontFamily: 'monospace',
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withOpacity(
                                        0.15,
                                      ), // Transparan success
                                      borderRadius: BorderRadius.circular(
                                        AppValues.radiusFull,
                                      ),
                                    ),
                                    child: Text(
                                      "ENTRY\nVERIFIED",
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.captionSemiBold
                                          .copyWith(color: AppColors.success),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppValues.spaceLg),
              child: ButtonPrimary(
                text: "Scan Next Ticket",
                backgroundColor: AppColors.primaryDark,
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.captionMuted.copyWith(letterSpacing: 1.0),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.bodyLgSemiBold.copyWith(
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildTearLine() {
    return Row(
      children: [
        Container(
          height: 24,
          width: 12,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
            border: Border.all(color: AppColors.border.withOpacity(0.3)),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final boxWidth = constraints.constrainWidth();
              const dashWidth = 6.0;
              const dashHeight = 2.0;
              final dashCount = (boxWidth / (2 * dashWidth)).floor();
              return Flex(
                direction: Axis.horizontal,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(dashCount, (_) {
                  return SizedBox(
                    width: dashWidth,
                    height: dashHeight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.border.withOpacity(0.5),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ),
        Container(
          height: 24,
          width: 12,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              bottomLeft: Radius.circular(12),
            ),
            border: Border.all(color: AppColors.border.withOpacity(0.3)),
          ),
        ),
      ],
    );
  }
}

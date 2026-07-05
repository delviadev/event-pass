import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:event_pass/modules/auth/cubit/auth_cubit.dart';
import 'package:event_pass/modules/auth/cubit/auth_state.dart';
import 'package:event_pass/modules/checkout/repository/checkout_repository.dart';
import 'package:event_pass/modules/event/model/event_model.dart';
import 'package:event_pass/modules/payment/view/payment_faliled_screen.dart';
import 'package:event_pass/modules/payment/view/payment_success_screen.dart';
import 'package:event_pass/shared/widgets/app_loading_indicator.dart';
import 'package:event_pass/shared/widgets/button_primary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class CheckoutScreen extends StatefulWidget {
  final EventModel event;
  final int ticketQuantity;
  final double ticketPrice;

  const CheckoutScreen({
    super.key,
    required this.event,
    required this.ticketQuantity,
    required this.ticketPrice,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final CheckoutRepository _repository = CheckoutRepository();

  int _selectedPaymentMethod = 0;

  final List<Map<String, dynamic>> _paymentMethods = [
    {'icon': Icons.credit_card, 'label': 'Credit Card'},
    {'icon': Icons.account_balance_wallet_outlined, 'label': 'Wallet'},
    {'icon': Icons.account_balance_outlined, 'label': 'Bank'},
  ];

  double get _subtotal => widget.ticketPrice * widget.ticketQuantity;

  double get _serviceFee => _subtotal * 0.05;

  double get _taxes => _subtotal * 0.025;

  double get _totalAmount => _subtotal + _serviceFee + _taxes;

  Future<void> _processPayment() async {
    final authState = context.read<AuthCubit>().state;

    if (authState is! AuthSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesi login tidak ditemukan, silakan login ulang.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final currentUser = authState.user;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) =>
              const AppLoadingIndicator(message: 'Processing payment...'),
    );
    try {
      final ticket = await _repository.purchaseTicket(
        event: widget.event,
        userId: currentUser.id,
        attendeeName: currentUser.displayName,
        quantity: widget.ticketQuantity,
        totalPrice: _totalAmount,
      );

      if (!mounted) return;
      Navigator.pop(context);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder:
              (context) => PaymentSuccessScreen(
                event: widget.event,
                ticketId: ticket.id ?? "",
                ticketQuantity: widget.ticketQuantity,
                subtotal: _subtotal,
                totalPaid: _totalAmount,
              ),
        ),
        (route) => route.isFirst,
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (context) => PaymentFailedScreen(
                event: widget.event,
                ticketQuantity: widget.ticketQuantity,
                subtotal: _subtotal,
                totalAmount: _totalAmount,
              ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Checkout",
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppValues.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Order Summary",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: AppValues.spaceMd),
                  buildOrderSummaryCard(),
                  const SizedBox(height: AppValues.spaceLg),
                  buildPriceBreakdownCard(),
                  const SizedBox(height: AppValues.spaceXl),
                  const Text(
                    "PAYMENT METHOD",
                    style: TextStyle(
                      fontSize: AppValues.fontCaption,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: AppValues.spaceMd),
                  buildPaymentMethods(),
                  const SizedBox(height: AppValues.spaceXl),
                  const Text(
                    "Promo Code",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: AppValues.spaceXs),
                  buildPromoCodeSection(),
                  const SizedBox(height: AppValues.spaceXl),
                  buildTermsText(),
                  const SizedBox(height: AppValues.spaceLg),
                ],
              ),
            ),
          ),
          buildBottomBar(),
        ],
      ),
    );
  }

  Widget buildOrderSummaryCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppValues.radiusLg),
        border: Border.all(color: AppColors.border.withOpacity(0.5)),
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
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppValues.radiusLg),
                ),
                child: Image.network(
                  widget.event.imageUrl,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (context, error, stackTrace) => Container(
                        height: 140,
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
                    horizontal: AppValues.spaceMd,
                    vertical: AppValues.spaceXs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryLight,
                    borderRadius: BorderRadius.circular(AppValues.radiusFull),
                  ),
                  child: const Text(
                    "VIP ACCESS",
                    style: TextStyle(
                      fontSize: AppValues.fontCaption,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(AppValues.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.event.title,
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppValues.spaceMd),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: AppValues.iconSm,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppValues.spaceXs),
                    Text(
                      DateFormat(
                        'MMM d, yyyy • hh:mm a',
                      ).format(widget.event.startDate),
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: AppValues.spaceXs),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: AppValues.iconSm,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppValues.spaceXs),
                    Expanded(
                      child: Text(
                        widget.event.location,
                        style: const TextStyle(color: AppColors.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPriceBreakdownCard() {
    return Container(
      padding: const EdgeInsets.all(AppValues.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppValues.radiusLg),
        border: Border.all(color: AppColors.border.withOpacity(0.5)),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Premium Admission",
                    style: TextStyle(
                      fontSize: AppValues.fontBodyLg,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppValues.spaceXxs),
                  Text(
                    "Quantity: ${widget.ticketQuantity}",
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
              Text(
                "\$${widget.ticketPrice.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppValues.spaceLg),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: AppValues.spaceLg),
          buildPriceRow("Subtotal", "\$${_subtotal.toStringAsFixed(2)}"),
          const SizedBox(height: AppValues.spaceSm),
          buildPriceRow(
            "Service Fee (5%)",
            "\$${_serviceFee.toStringAsFixed(2)}",
          ),
          const SizedBox(height: AppValues.spaceSm),
          buildPriceRow("Taxes", "\$${_taxes.toStringAsFixed(2)}"),
          const SizedBox(height: AppValues.spaceLg),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: AppValues.spaceLg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total Amount",
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "\$${_totalAmount.toStringAsFixed(2)}",
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildPriceRow(String label, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        Text(amount, style: const TextStyle(color: AppColors.textSecondary)),
      ],
    );
  }

  Widget buildPaymentMethods() {
    return Row(
      children: List.generate(_paymentMethods.length, (index) {
        final isSelected = _selectedPaymentMethod == index;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedPaymentMethod = index;
              });
            },
            child: Container(
              margin: EdgeInsets.only(
                right:
                    index < _paymentMethods.length - 1 ? AppValues.spaceSm : 0,
              ),
              padding: const EdgeInsets.symmetric(vertical: AppValues.spaceLg),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppValues.radiusMd),
                border: Border.all(
                  color: isSelected ? AppColors.primaryDark : AppColors.border,
                  width: isSelected ? AppValues.borderMedium : 1.0,
                ),
                boxShadow:
                    isSelected
                        ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.1),
                            blurRadius: AppValues.elevationSm,
                            offset: const Offset(0, 2),
                          ),
                        ]
                        : null,
              ),
              child: Column(
                children: [
                  Icon(
                    _paymentMethods[index]['icon'],
                    color:
                        isSelected
                            ? AppColors.primaryDark
                            : AppColors.textSecondary,
                    size: AppValues.iconLg,
                  ),
                  const SizedBox(height: AppValues.spaceSm),
                  Text(
                    _paymentMethods[index]['label'],
                    style: TextStyle(
                      fontSize: AppValues.fontCaption,
                      fontWeight: FontWeight.w600,
                      color:
                          isSelected
                              ? AppColors.primaryDark
                              : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget buildPromoCodeSection() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TextField(
            decoration: InputDecoration(
              hintText: "ENTER CODE",
              hintStyle: const TextStyle(color: AppColors.textMuted),
              filled: true,
              fillColor: AppColors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppValues.spaceMd,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppValues.radiusMd),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppValues.radiusMd),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppValues.spaceMd),
        Expanded(
          flex: 1,
          child: SizedBox(
            height: AppValues.inputHeight,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppValues.radiusSm),
                ),
                elevation: 0,
              ),
              child: const Text(
                "APPLY",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildTermsText() {
    return RichText(
      textAlign: TextAlign.center,
      text: const TextSpan(
        style: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
          height: 1.5,
        ),
        children: [
          TextSpan(
            text: "By clicking \"Confirm & pay\", you agree to EventPass ",
          ),
          TextSpan(
            text: "Terms of Service",
            style: TextStyle(decoration: TextDecoration.underline),
          ),
          TextSpan(text: " and "),
          TextSpan(
            text: "Refund Policy",
            style: TextStyle(decoration: TextDecoration.underline),
          ),
          TextSpan(text: "."),
        ],
      ),
    );
  }

  Widget buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(AppValues.spaceLg),
      decoration: const BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: AppValues.elevationLg,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: ButtonPrimary(
          text: "Confirm & pay \$${_totalAmount.toStringAsFixed(2)}",
          icon: Icons.lock_outline,
          backgroundColor: AppColors.primaryDark,
          onPressed: _processPayment,
        ),
      ),
    );
  }
}

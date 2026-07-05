import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_text_styles.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:event_pass/modules/ticket/bloc/ticket_detail_cubit.dart';
import 'package:event_pass/modules/ticket/bloc/ticket_detail_state.dart';
import 'package:event_pass/modules/ticket/model/ticket_model.dart';
import 'package:event_pass/modules/ticket/repository/ticket_repository.dart';
import 'package:event_pass/shared/widgets/app_loading_indicator.dart';
import 'package:event_pass/shared/widgets/button_primary.dart';
import 'package:event_pass/shared/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

class TicketDetailScreen extends StatelessWidget {
  final String ticketId;

  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (_) =>
              TicketDetailCubit(TicketRepository())
                ..fetchTicketDetail(ticketId),
      child: _TicketDetailBody(ticketId: ticketId),
    );
  }
}

class _TicketDetailBody extends StatelessWidget {
  const _TicketDetailBody({required this.ticketId});

  final String ticketId;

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
          "Ticket",
          style: AppTextStyles.title.copyWith(color: AppColors.primaryDark),
        ),
      ),
      body: BlocBuilder<TicketDetailCubit, TicketDetailState>(
        builder: (context, state) {
          return switch (state) {
            TicketDetailInitial() || TicketDetailLoading() =>
              const AppLoadingIndicator(message: 'Memuat tiket...'),
            TicketDetailError(:final failure) => AppStateMessage(
              message: failure.message,
              icon: Icons.error_outline,
              actionLabel: 'Coba lagi',
              onAction:
                  () => context.read<TicketDetailCubit>().fetchTicketDetail(
                    ticketId,
                  ),
            ),
            TicketDetailLoaded(:final ticket) => _buildContent(ticket, context),
          };
        },
      ),
    );
  }

  Widget _buildContent(TicketModel ticket, BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppValues.spaceLg,
        AppValues.spaceLg,
        AppValues.spaceLg,
        AppValues.spaceLg + MediaQuery.of(context).viewPadding.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppValues.radiusLg),
          border: Border.all(color: AppColors.border.withOpacity(0.5)),
        ),
        child: Column(
          children: [
            buildHeaderImage(ticket),
            Padding(
              padding: const EdgeInsets.all(AppValues.spaceLg),
              child: Column(
                children: [
                  buildEventInfo(ticket),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppValues.spaceMd),
                    child: DashedLine(),
                  ),
                  buildQrCodeSection(ticket),
                  const SizedBox(height: AppValues.spaceMd),
                  buildPassId(ticket),
                  const SizedBox(height: AppValues.spaceLg),
                  buildUserInfoCard(ticket),
                  const SizedBox(height: AppValues.spaceLg),
                  ButtonPrimary(
                    text: "Add to Apple Wallet",
                    icon: Icons.wallet,
                    backgroundColor: AppColors.primaryDark,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            buildFooterActions(ticket),
          ],
        ),
      ),
    );
  }

  Widget buildHeaderImage(TicketModel ticket) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppValues.radiusLg),
          ),
          child: Image.network(
            ticket.imageUrl ?? '',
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
          left: AppValues.spaceMd,
          top: AppValues.spaceMd,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppValues.spaceSm,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color:
                  ticket.isUsed ? AppColors.border : AppColors.secondaryLight,
              borderRadius: BorderRadius.circular(AppValues.radiusFull),
            ),
            child: Row(
              children: [
                Icon(
                  ticket.isUsed
                      ? Icons.check_circle
                      : Icons.check_circle_outline,
                  size: 14,
                  color: AppColors.primaryDark,
                ),
                const SizedBox(width: 4),
                Text(
                  ticket.isUsed ? "USED" : "VALID",
                  style: AppTextStyles.captionSemiBold.copyWith(
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget buildEventInfo(TicketModel ticket) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ticket.eventName ?? 'Untitled Event',
          style: AppTextStyles.title.copyWith(
            color: AppColors.primaryDark,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: AppValues.spaceSm),
        Row(
          children: [
            const Icon(Icons.calendar_today, size: 14),
            const SizedBox(width: 4),
            Text(
              ticket.eventDate != null
                  ? DateFormat('MMM d, yyyy • h:mm a').format(ticket.eventDate!)
                  : '-',
              style: AppTextStyles.bodySecondary,
            ),
          ],
        ),
        Row(
          children: [
            const Icon(Icons.location_on, size: 14),
            const SizedBox(width: 4),
            Text(ticket.location ?? '-', style: AppTextStyles.bodySecondary),
          ],
        ),
      ],
    );
  }

  Widget buildQrCodeSection(TicketModel ticket) {
    final qrData = ticket.qrCodeData ?? ticket.id ?? '';

    return Container(
      padding: const EdgeInsets.all(AppValues.spaceMd),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.primaryDark),
        borderRadius: BorderRadius.circular(AppValues.radiusMd),
      ),
      child: Column(
        children: [
          if (qrData.isEmpty)
            const SizedBox(
              width: 160,
              height: 160,
              child: Icon(Icons.qr_code, size: 120, color: AppColors.textMuted),
            )
          else
            QrImageView(
              data: qrData,
              size: 160,
              backgroundColor: AppColors.white,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: AppColors.primaryDark,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: AppColors.primaryDark,
              ),
            ),
          const SizedBox(height: AppValues.spaceXs),
          Text(
            "TICKET: ${(ticket.eventName ?? '').toUpperCase()}",
            style: AppTextStyles.captionMuted.copyWith(fontSize: 8),
          ),
        ],
      ),
    );
  }

  Widget buildPassId(TicketModel ticket) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppValues.spaceMd,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(AppValues.radiusFull),
      ),
      child: Text(
        "#${ticket.id ?? '-'}",
        style: AppTextStyles.bodySemiBold.copyWith(
          color: AppColors.primaryDark,
        ),
      ),
    );
  }

  Widget buildUserInfoCard(TicketModel ticket) {
    return Container(
      padding: const EdgeInsets.all(AppValues.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppValues.radiusMd),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Holder", style: AppTextStyles.captionMuted),
              Text(
                ticket.attendeeName ?? '-',
                style: AppTextStyles.bodyLgSemiBold,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text("Quantity", style: AppTextStyles.captionMuted),
              Text(
                "${ticket.quantity ?? 1}x",
                style: AppTextStyles.bodyLgSemiBold,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildFooterActions(TicketModel ticket) {
    return Row(
      children: [
        Expanded(
          child: TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.share_outlined),
            label: const Text("Share Ticket"),
          ),
        ),
        Container(height: 40, width: 1, color: AppColors.border),
        Expanded(
          child: TextButton.icon(
            onPressed: ticket.isUsed ? null : () {},
            icon: Icon(
              Icons.cancel_outlined,
              color: ticket.isUsed ? AppColors.textDisabled : Colors.red,
            ),
            label: Text(
              "Cancel Pass",
              style: TextStyle(
                color: ticket.isUsed ? AppColors.textDisabled : Colors.red,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class DashedLine extends StatelessWidget {
  const DashedLine({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        40,
        (index) => Expanded(
          child: Container(
            height: 1,
            color: index % 2 == 0 ? AppColors.border : Colors.transparent,
          ),
        ),
      ),
    );
  }
}

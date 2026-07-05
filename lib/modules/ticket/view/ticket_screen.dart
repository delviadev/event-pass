import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_text_styles.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:event_pass/modules/auth/cubit/auth_cubit.dart';
import 'package:event_pass/modules/auth/cubit/auth_state.dart';
import 'package:event_pass/modules/ticket/bloc/ticket_cubit.dart';
import 'package:event_pass/modules/ticket/bloc/ticket_state.dart';
import 'package:event_pass/modules/ticket/model/ticket_model.dart';
import 'package:event_pass/modules/ticket/widgets/ticket_card_item.dart';
import 'package:event_pass/shared/widgets/app_loading_indicator.dart';
import 'package:event_pass/shared/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'ticket_detail_screen.dart';

class TicketScreen extends StatelessWidget {
  const TicketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final authState = context.read<AuthCubit>().state;
        final userId = authState is AuthSuccess ? authState.user.id : '';

        return TicketCubit(userId: userId)..fetchTickets();
      },
      child: const _TicketScreenBody(),
    );
  }
}

class _TicketScreenBody extends StatelessWidget {
  const _TicketScreenBody();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: CustomAppBar(
        title: Text(
          "My Tickets",
          style: AppTextStyles.title.copyWith(color: AppColors.primaryDark),
        ),
      ),
      body: BlocBuilder<TicketCubit, TicketState>(
        builder: (context, state) {
          return switch (state) {
            TicketInitial() || TicketLoading() => const AppLoadingIndicator(
              message: 'Memuat tiket kamu...',
            ),
            TicketError(:final failure) => AppStateMessage(
              message: failure.message,
              icon: Icons.error_outline,
              actionLabel: 'Coba lagi',
              onAction: () => context.read<TicketCubit>().fetchTickets(),
            ),
            TicketLoaded(:final tickets) =>
              tickets.isEmpty
                  ? const AppStateMessage(
                    message:
                        'Kamu belum punya tiket.\nYuk jelajahi event dan beli tiket pertamamu!',
                    icon: Icons.confirmation_number_outlined,
                  )
                  : _buildTicketList(context, tickets),
          };
        },
      ),
    );
  }

  Widget _buildTicketList(BuildContext context, List<TicketModel> tickets) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppValues.spaceLg),
      itemCount: tickets.length,
      itemBuilder: (context, index) {
        final ticket = tickets[index];

        return TicketCardItem(
          imageUrl: ticket.imageUrl ?? '',
          title: ticket.eventName ?? 'Untitled Event',
          date:
              ticket.eventDate != null
                  ? DateFormat('MMM d, yyyy • h:mm a').format(ticket.eventDate!)
                  : '-',
          location: ticket.location ?? '-',
          qrData: ticket.qrCodeData ?? '',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => TicketDetailScreen(ticketId: ticket.id ?? ''),
              ),
            );
          },
        );
      },
    );
  }
}

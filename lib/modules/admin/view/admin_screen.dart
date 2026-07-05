import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_text_styles.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:event_pass/modules/admin/cubit/admin_cubit.dart';
import 'package:event_pass/modules/admin/cubit/admin_state.dart';
import 'package:event_pass/shared/widgets/app_loading_indicator.dart';
import 'package:event_pass/shared/widgets/button_primary.dart';
import 'package:event_pass/shared/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminCubit()..fetchReport(),
      child: const _AdminScreenBody(),
    );
  }
}

class _AdminScreenBody extends StatelessWidget {
  const _AdminScreenBody();

  static final _currencyFormat = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  static const _avatarPalette = [
    Color(0xFFA6C8FF),
    Color(0xFFC4D7FF),
    Color(0xFFFFC4C4),
    Color(0xFFC4C9FF),
    Color(0xFFC4E0FF),
    Color(0xFFFFE0B2),
  ];

  Color _colorForName(String name) {
    final index = name.hashCode.abs() % _avatarPalette.length;
    return _avatarPalette[index];
  }

  String _initialsForName(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: CustomAppBar(
        title: Text(
          "EventPass",
          style: AppTextStyles.title.copyWith(
            color: AppColors.primaryDark,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: false,
      ),
      body: BlocBuilder<AdminCubit, AdminState>(
        builder: (context, state) {
          return switch (state) {
            AdminInitial() || AdminLoading() => const AppLoadingIndicator(
              message: 'Memuat laporan...',
            ),
            AdminError(:final failure) => AppStateMessage(
              message: failure.message,
              icon: Icons.error_outline,
              actionLabel: 'Coba lagi',
              onAction: () => context.read<AdminCubit>().fetchReport(),
            ),
            AdminLoaded() => _buildContent(context, state),
          };
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, AdminLoaded state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppValues.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildHeader(),
          const SizedBox(height: AppValues.spaceLg),
          buildRevenueCard(state, context),
          const SizedBox(height: AppValues.spaceLg),
          buildTicketsSoldCard(state, context),
          const SizedBox(height: AppValues.spaceLg),
          buildAvgPriceCard(state, context),
          const SizedBox(height: AppValues.spaceXl),
          buildTransactionTable(state),
          const SizedBox(height: AppValues.spaceXl),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Sales Report",
          style: AppTextStyles.title.copyWith(
            fontSize: 28,
            color: AppColors.primaryDark,
          ),
        ),
        const SizedBox(height: AppValues.spaceXs),
        Text(
          "Real-time overview of ticket performance and revenue streams.",
          style: AppTextStyles.bodySecondary.copyWith(height: 1.5),
        ),
        const SizedBox(height: AppValues.spaceLg),
        ButtonPrimary(
          text: "Download report",
          icon: Icons.download_outlined,
          backgroundColor: AppColors.primaryDark,
          onPressed: () {
            // TODO: export tickets jadi CSV, nanti dibahas terpisah
          },
        ),
      ],
    );
  }

  Widget buildRevenueCard(AdminLoaded state, BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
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
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -10,
            child: Icon(
              Icons.payments_outlined,
              size: 100,
              color: AppColors.border.withOpacity(0.3),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "TOTAL REVENUE",
                style: AppTextStyles.captionSemiBold.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: AppValues.spaceXs),
              Text(
                _currencyFormat.format(state.totalRevenue),
                style: AppTextStyles.title.copyWith(
                  color: AppColors.primaryDark,
                  fontSize: 28,
                ),
              ),
              const SizedBox(height: AppValues.spaceXs),
              Text(
                "Dari ${state.tickets.length} transaksi tercatat.",
                style: AppTextStyles.captionMuted,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildTicketsSoldCard(AdminLoaded state, BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.all(AppValues.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppValues.radiusLg),
        border: Border.all(color: AppColors.border.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppValues.spaceSm),
            decoration: BoxDecoration(
              color: AppColors.infoBg,
              borderRadius: BorderRadius.circular(AppValues.radiusMd),
            ),
            child: const Icon(
              Icons.confirmation_num_outlined,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: AppValues.spaceMd),
          Text(
            "TICKETS SOLD",
            style: AppTextStyles.captionSemiBold.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: AppValues.spaceXxs),
          Text(
            "${state.ticketsSold}",
            style: AppTextStyles.title.copyWith(fontSize: 24),
          ),
          const SizedBox(height: AppValues.spaceMd),
          Text(
            "Tersebar di ${state.uniqueEventCount} event.",
            style: AppTextStyles.bodySecondary.copyWith(fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget buildAvgPriceCard(AdminLoaded state, BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.all(AppValues.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppValues.radiusLg),
        border: Border.all(color: AppColors.border.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppValues.spaceSm),
            decoration: BoxDecoration(
              color: AppColors.infoBg,
              borderRadius: BorderRadius.circular(AppValues.radiusMd),
            ),
            child: const Icon(
              Icons.pie_chart_outline,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: AppValues.spaceMd),
          Text(
            "AVG. PRICE",
            style: AppTextStyles.captionSemiBold.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: AppValues.spaceXxs),
          Text(
            _currencyFormat.format(state.avgPrice),
            style: AppTextStyles.title.copyWith(fontSize: 24),
          ),
          const SizedBox(height: AppValues.spaceMd),
          Text(
            "Calculated from total sales.",
            style: AppTextStyles.bodySecondary.copyWith(fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget buildTransactionTable(AdminLoaded state) {
    final transactions = state.sortedByNewest;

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
          Padding(
            padding: const EdgeInsets.all(AppValues.spaceLg),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Recent Transactions",
                  style: AppTextStyles.title.copyWith(
                    fontSize: 16,
                    color: AppColors.primaryDark,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.filter_list),
                      onPressed: () {},
                      color: AppColors.textPrimary,
                    ),
                    IconButton(
                      icon: const Icon(Icons.more_vert),
                      onPressed: () {},
                      color: AppColors.textPrimary,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          if (transactions.isEmpty)
            const Padding(
              padding: EdgeInsets.all(AppValues.spaceXl),
              child: Center(
                child: Text(
                  "Belum ada transaksi.",
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingTextStyle: AppTextStyles.captionSemiBold.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 1.0,
                ),
                dataTextStyle: AppTextStyles.body,
                columnSpacing: 24,
                horizontalMargin: AppValues.spaceLg,
                columns: const [
                  DataColumn(label: Text("TRANSACTION ID")),
                  DataColumn(label: Text("CUSTOMER")),
                  DataColumn(label: Text("EVENT")),
                  DataColumn(label: Text("QTY")),
                  DataColumn(label: Text("TOTAL")),
                ],
                rows:
                    transactions.map((ticket) {
                      final name = ticket.attendeeName ?? 'Unknown';
                      final shortId =
                          (ticket.id ?? '').length >= 6
                              ? ticket.id!.substring(0, 6).toUpperCase()
                              : (ticket.id ?? '-');

                      return DataRow(
                        cells: [
                          DataCell(
                            Text(
                              "#$shortId",
                              style: AppTextStyles.bodySemiBold.copyWith(
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                          DataCell(
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: _colorForName(name),
                                  child: Text(
                                    _initialsForName(name),
                                    style: AppTextStyles.captionSemiBold
                                        .copyWith(
                                          color: AppColors.primaryDark,
                                          fontSize: 10,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: AppValues.spaceSm),
                                Text(name, style: AppTextStyles.bodySemiBold),
                              ],
                            ),
                          ),
                          DataCell(
                            Text(
                              ticket.eventName ?? '-',
                              style: AppTextStyles.bodySecondary,
                            ),
                          ),
                          DataCell(Text("${ticket.quantity ?? 1}")),
                          DataCell(
                            Text(
                              _currencyFormat.format(ticket.totalPrice ?? 0),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
              ),
            ),
          const Divider(color: AppColors.border, height: 1),
          Padding(
            padding: const EdgeInsets.all(AppValues.spaceLg),
            child: Text(
              "Menampilkan seluruh ${transactions.length} transaksi.",
              style: AppTextStyles.captionMuted,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:event_pass/modules/auth/cubit/auth_cubit.dart';
import 'package:event_pass/modules/auth/view/login_screen.dart';
import 'package:event_pass/modules/event/bloc/event_cubit.dart';
import 'package:event_pass/modules/event/bloc/event_state.dart';
import 'package:event_pass/modules/event/model/event_model.dart';
import 'package:event_pass/modules/event/widgets/event_card_item.dart';
import 'package:event_pass/shared/widgets/app_bottom_sheets.dart';
import 'package:event_pass/shared/widgets/app_loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'event_detail_screen.dart';

class EventScreen extends StatelessWidget {
  const EventScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EventCubit()..fetchEvents(),
      child: const _EventScreenBody(),
    );
  }
}

class _EventScreenBody extends StatefulWidget {
  const _EventScreenBody();

  @override
  State<_EventScreenBody> createState() => _EventScreenBodyState();
}

class _EventScreenBodyState extends State<_EventScreenBody> {
  int _selectedTabIndex = 0;
  int _selectedCategoryIndex = 0;

  final List<String> categories = [
    "All Events",
    "Music",
    "Sports",
    "Technology",
    "Lainnya",
  ];

  List<EventModel> _applyFilters(EventLoaded state) {
    final byTab =
        _selectedTabIndex == 0 ? state.upcomingEvents : state.ongoingEvents;
    if (_selectedCategoryIndex == 0) return byTab;
    final selectedCategory = categories[_selectedCategoryIndex];
    return byTab.where((e) => e.category == selectedCategory).toList();
  }

  void _handleLogout(BuildContext context) {
    AppBottomSheets.showConfirmation(
      context: context,
      title: 'Logout',
      message: 'Yakin mau logout dari akun ini?',
      confirmText: 'Logout',
      cancelText: 'Batal',
      icon: Icons.logout,
      iconColor: AppColors.error,
      onConfirm: () async {
        await context.read<AuthCubit>().logout();

        if (!context.mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Row(
          children: [
            const Icon(
              Icons.calendar_month_outlined,
              color: AppColors.primary,
              size: AppValues.iconLg,
            ),
            const SizedBox(width: AppValues.spaceXs),
            Text(
              "EventPass",
              style: TextStyle(
                color: AppColors.primary,
                fontSize: AppValues.fontTitle,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.textPrimary),
            onPressed: () => _handleLogout(context),
          ),
          IconButton(
            icon: const Icon(
              Icons.notifications_none,
              color: AppColors.textPrimary,
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: BlocBuilder<EventCubit, EventState>(
        builder: (context, state) {
          return switch (state) {
            EventInitial() || EventLoading() => const AppLoadingIndicator(
              message: 'Memuat event...',
            ),
            EventError(:final failure) => AppStateMessage(
              message: failure.message,
              icon: Icons.error_outline,
              actionLabel: 'Coba lagi',
              onAction: () => context.read<EventCubit>().fetchEvents(),
            ),
            EventLoaded() => _buildContent(context, state),
          };
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, EventLoaded state) {
    final filteredEvents = _applyFilters(state);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppValues.spaceLg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppValues.spaceLg),
            child: buildSearchAndFilter(),
          ),
          const SizedBox(height: AppValues.spaceLg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppValues.spaceLg),
            child: buildTabToggle(),
          ),
          const SizedBox(height: AppValues.spaceLg),
          buildCategory(),
          const SizedBox(height: AppValues.spaceLg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppValues.spaceLg),
            child:
                filteredEvents.isEmpty
                    ? const AppStateMessage(
                      message: 'Belum ada event di kategori/tab ini.',
                      icon: Icons.event_busy_outlined,
                    )
                    : buildEventList(filteredEvents),
          ),
          const SizedBox(height: AppValues.spaceLg),
        ],
      ),
    );
  }

  Widget buildSearch() {
    return TextField(
      decoration: InputDecoration(
        hintText: "Search concerts, sports, festiv...",
        hintStyle: const TextStyle(color: AppColors.textMuted),
        prefixIcon: const Icon(Icons.search, color: AppColors.neutral),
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
    );
  }

  Widget buildFilter() {
    return Container(
      height: AppValues.inputHeight,
      width: AppValues.inputHeight,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppValues.radiusMd),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: AppValues.elevationSm,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: const Icon(
          Icons.tune,
          color: AppColors.white,
          size: AppValues.iconMd,
        ),
        onPressed: () {},
      ),
    );
  }

  Widget buildSearchAndFilter() {
    return Row(
      children: [
        Expanded(child: buildSearch()),
        const SizedBox(width: AppValues.spaceMd),
        buildFilter(),
      ],
    );
  }

  Widget buildTabToggle() {
    return Container(
      height: AppValues.buttonHeight,
      padding: const EdgeInsets.all(AppValues.spaceXxs),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppValues.radiusMd),
      ),
      child: Row(
        children: [
          _buildTabItem(label: "Upcoming", index: 0),
          _buildTabItem(label: "Ongoing", index: 1),
        ],
      ),
    );
  }

  Widget _buildTabItem({required String label, required int index}) {
    final isSelected = _selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTabIndex = index),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? AppColors.white : AppColors.transparent,
            borderRadius: BorderRadius.circular(AppValues.radiusSm),
            boxShadow:
                isSelected
                    ? const [
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: AppValues.elevationSm,
                        offset: Offset(0, 1),
                      ),
                    ]
                    : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color:
                  isSelected ? AppColors.primaryDark : AppColors.textSecondary,
              fontSize: AppValues.fontBody,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildCategory() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppValues.spaceLg),
        itemCount: categories.length,
        separatorBuilder:
            (context, index) => const SizedBox(width: AppValues.spaceXs),
        itemBuilder: (context, index) {
          final isSelected = _selectedCategoryIndex == index;

          return GestureDetector(
            onTap: () => setState(() => _selectedCategoryIndex = index),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppValues.spaceLg,
              ),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.infoBg,
                borderRadius: BorderRadius.circular(AppValues.radiusFull),
              ),
              alignment: Alignment.center,
              child: Text(
                categories[index],
                style: TextStyle(
                  fontSize: AppValues.fontBody,
                  color:
                      isSelected
                          ? AppColors.textOnPrimary
                          : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildEventList(List<EventModel> events) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];

        return EventCardItem(
          imageUrl: event.imageUrl,
          title: event.title,
          location: event.location,
          month: DateFormat('MMM').format(event.startDate).toUpperCase(),
          date: DateFormat('d').format(event.startDate),
          price:
              event.price == 0
                  ? 'Free'
                  : NumberFormat.currency(
                    symbol: '\$',
                    decimalDigits: 2,
                  ).format(event.price),
          isFavorite: index % 3 == 0,
          statusBadgeText:
              event.isSoldOut
                  ? 'Sold Out'
                  : (event.remainingQuota <= 20 ? 'Selling Fast' : null),
          statusBadgeColor:
              event.isSoldOut
                  ? AppColors.error
                  : (event.remainingQuota <= 20
                      ? AppColors.secondaryLight
                      : null),
          isOngoing: event.isOngoing,
          category: event.category,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EventDetailScreen(event: event),
              ),
            );
          },
        );
      },
    );
  }
}

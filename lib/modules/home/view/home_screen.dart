import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/modules/admin/view/admin_screen.dart';
import 'package:event_pass/modules/auth/cubit/auth_cubit.dart';
import 'package:event_pass/modules/auth/cubit/auth_state.dart';
import 'package:event_pass/modules/event/view/event_screen.dart';
import 'package:event_pass/modules/scan/view/scan_ticket_screen.dart';
import 'package:event_pass/modules/ticket/view/ticket_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final isAdmin = authState is AuthSuccess && authState.user.isAdmin;

    final screens = isAdmin ? _adminScreens : _userScreens;
    final destinations = isAdmin ? _adminDestinations : _userDestinations;

    final safeIndex = _selectedIndex < screens.length ? _selectedIndex : 0;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: screens[safeIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: safeIndex,
          onDestinationSelected: _onItemTapped,
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.secondaryLight,
          destinations: destinations,
        ),
      ),
    );
  }

  static const _userScreens = [EventScreen(), TicketScreen()];

  static const _userDestinations = [
    NavigationDestination(
      icon: Icon(Icons.confirmation_num_outlined),
      selectedIcon: Icon(Icons.confirmation_num, color: AppColors.primaryDark),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.local_activity_outlined),
      selectedIcon: Icon(Icons.local_activity, color: AppColors.primaryDark),
      label: 'Tickets',
    ),
  ];

  static const _adminScreens = [
    EventScreen(),
    ScanTicketScreen(),
    AdminScreen(),
  ];

  static const _adminDestinations = [
    NavigationDestination(
      icon: Icon(Icons.confirmation_num_outlined),
      selectedIcon: Icon(Icons.confirmation_num, color: AppColors.primaryDark),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.qr_code_scanner),
      selectedIcon: Icon(Icons.qr_code_scanner, color: AppColors.primaryDark),
      label: 'Scanner',
    ),
    NavigationDestination(
      icon: Icon(Icons.grid_view),
      selectedIcon: Icon(Icons.grid_view, color: AppColors.primaryDark),
      label: 'Admin',
    ),
  ];
}

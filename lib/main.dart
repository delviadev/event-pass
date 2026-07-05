import 'package:event_pass/firebase_options.dart';
import 'package:event_pass/modules/auth/view/login_screen.dart';
import 'package:event_pass/modules/home/view/home_screen.dart';
import 'package:event_pass/shared/widgets/app_loading_indicator.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'modules/auth/cubit/auth_cubit.dart';
import 'modules/auth/cubit/auth_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(),
      child: const MaterialApp(home: AuthGate()),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    context.read<AuthCubit>().checkAuthStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          return switch (state) {
            AuthInitial() ||
            AuthLoading() => const AppLoadingIndicator(message: 'Memuat...'),
            AuthSuccess() => const HomeScreen(),
            AuthUnauthenticated() || AuthError() => const LoginScreen(),
          };
        },
      ),
    );
  }
}

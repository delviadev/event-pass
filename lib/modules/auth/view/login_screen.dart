import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_text_styles.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:event_pass/modules/auth/cubit/auth_cubit.dart';
import 'package:event_pass/modules/auth/cubit/auth_state.dart';
import 'package:event_pass/modules/home/view/home_screen.dart';
import 'package:event_pass/shared/widgets/button_primary.dart';
import 'package:event_pass/shared/widgets/custom_outlined_button.dart';
import 'package:event_pass/shared/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// NOTE: AuthCubit sekarang di-provide di main.dart (app-level), jadi
// LoginScreen TIDAK lagi membungkus dirinya sendiri dengan BlocProvider.
// Ini penting supaya AuthCubit tetap hidup setelah LoginScreen di-pop
// (misal dipakai lagi untuk logout di AdminHomeScreen/EventScreen).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitLogin() {
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().login(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  void _navigateByRole(BuildContext context, AuthSuccess state) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.failure.message),
                backgroundColor: AppColors.error,
              ),
            );
        }

        if (state is AuthSuccess) {
          _navigateByRole(context, state);
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.surface, AppColors.surfaceAlt],
              ),
            ),
            child: Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppValues.spaceLg,
                    vertical: AppValues.spaceXxl,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      buildHeader(),
                      Container(
                        padding: const EdgeInsets.all(AppValues.spaceLg),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(
                            AppValues.radiusMd,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: AppValues.spaceLg,
                              offset: Offset(0, AppValues.elevationLg),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildTextFields(),
                            buildLoginButton(isLoading),
                            const SizedBox(height: AppValues.spaceLg),
                            buildDivider(),
                            const SizedBox(height: AppValues.spaceLg),
                            buildLoginWithGoogleButton(),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppValues.spaceXl),
                      buildRegister(),
                      const SizedBox(height: AppValues.spaceLg),
                      buildEncryptionBadge(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildHeader() {
    return Column(
      children: [
        Text(
          "EventPass",
          style: AppTextStyles.heading.copyWith(color: AppColors.primary),
        ),
        const SizedBox(height: AppValues.spaceXs),
        const Text(
          "Access your secure portal",
          style: AppTextStyles.bodyLgSecondary,
        ),
        const SizedBox(height: AppValues.spaceXl),
      ],
    );
  }

  Widget buildTextFields() {
    return Column(
      children: [
        CustomTextField(
          controller: _emailController,
          label: "Email Address",
          hintText: "alex.morgan@company.com",
          keyboardType: TextInputType.emailAddress,
          prefixIcon: Icons.mail_outline,
        ),
        const SizedBox(height: AppValues.spaceLg),
        CustomTextField(
          controller: _passwordController,
          label: "Password",
          hintText: "••••••••",
          obscureText: _obscurePassword,
          prefixIcon: Icons.lock_outline,
          labelAction: GestureDetector(
            onTap: () {},
            child: const Text("Forgot?", style: AppTextStyles.action),
          ),
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: AppColors.textMuted,
              size: AppValues.iconMd,
            ),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),
        ),
        const SizedBox(height: AppValues.spaceLg),
      ],
    );
  }

  Widget buildLoginButton(bool isLoading) {
    return ButtonPrimary(
      text: isLoading ? "Please wait..." : "Login",
      icon: Icons.arrow_forward,
      onPressed: isLoading ? null : _submitLogin,
    );
  }

  Widget buildDivider() {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.divider)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppValues.spaceMd),
          child: Text(
            "OR",
            style: AppTextStyles.captionSemiBold.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.divider)),
      ],
    );
  }

  Widget buildLoginWithGoogleButton() {
    return CustomOutlinedButton(
      text: "Continue with Google",
      leading: Image.asset(
        "assets/images/img_google_logo.png",
        height: AppValues.iconMd,
      ),
      onPressed: () {},
    );
  }

  Widget buildRegister() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Don't have an account? ",
          style: AppTextStyles.bodySecondary,
        ),
        GestureDetector(
          onTap: () {},
          child: const Text("Register", style: AppTextStyles.action),
        ),
      ],
    );
  }

  Widget buildEncryptionBadge() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.shield_outlined,
          size: AppValues.iconSm,
          color: AppColors.textMuted,
        ),
        const SizedBox(width: AppValues.spaceXxs),
        Text(
          "END-TO-END ENCRYPTED",
          style: AppTextStyles.captionMuted.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

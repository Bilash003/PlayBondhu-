import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:go_router/go_router.dart";
import "package:google_fonts/google_fonts.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "package:playbondhu/core/constants/app_constants.dart";
import "package:playbondhu/core/router/app_routes.dart";
import "package:playbondhu/core/theme/app_theme.dart";
import "package:playbondhu/features/auth/domain/bd_phone.dart";
import "package:playbondhu/features/auth/presentation/providers/auth_notifier.dart";
import "package:playbondhu/features/auth/presentation/utils/auth_error_messages.dart";
import "package:playbondhu/features/auth/presentation/utils/auth_navigation.dart";

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  bool _isSignUp = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final e164 = BdPhone.tryParseToE164(_phoneController.text);
    if (e164 == null) {
      _showSnack(BdPhone.validationMessage());
      return;
    }

    FocusScope.of(context).unfocus();
    try {
      final result = await ref.read(authNotifierProvider.notifier).sendPhoneOtp(e164);
      if (!mounted) return;
      if (result.alreadySignedIn) {
        await navigateAfterSignIn(context, ref);
        return;
      }
      context.push(AppPaths.otp);
    } catch (e) {
      if (mounted) _showSnack(authErrorMessage(e));
    }
  }

  Future<void> _google() async {
    FocusScope.of(context).unfocus();
    try {
      await ref.read(authNotifierProvider.notifier).signInWithGoogle();
      if (!mounted) return;
      await navigateAfterSignIn(context, ref);
    } catch (e) {
      if (mounted) _showSnack(authErrorMessage(e));
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.cardDark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authUi = ref.watch(authNotifierProvider);
    final loading = authUi.isLoading;

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppInsets.screen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.lg),
              Text(
                _isSignUp ? AppStrings.authCreateAccountTitle : AppStrings.authSignInTitle,
                style: GoogleFonts.syne(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                _isSignUp
                    ? "We will text you a code to verify your Bangladesh mobile number."
                    : "Sign in with your mobile number or Google.",
                style: GoogleFonts.dmSans(
                  fontSize: 15,
                  height: 1.4,
                  color: Colors.white.withValues(alpha: 0.65),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                AppStrings.authFieldPhone,
                style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm + 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Text(
                      BdPhone.prefix,
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextField(
                      controller: _phoneController,
                      enabled: !loading,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r"[0-9]")),
                        LengthLimitingTextInputFormatter(11),
                      ],
                      style: GoogleFonts.dmSans(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: AppStrings.authPhoneHint,
                        hintStyle: GoogleFonts.dmSans(
                          color: Colors.white.withValues(alpha: 0.35),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: loading ? null : _sendOtp,
                  child: loading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(AppStrings.authSendOtp),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: loading ? null : _google,
                  icon: Icon(
                    Icons.g_mobiledata_rounded,
                    size: 28,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                  label: Text(
                    AppStrings.authSignInWithGoogle,
                    style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: TextButton(
                  onPressed: loading
                      ? null
                      : () => setState(() => _isSignUp = !_isSignUp),
                  child: Text(
                    _isSignUp ? AppStrings.authToggleSignIn : AppStrings.authToggleRegister,
                    style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

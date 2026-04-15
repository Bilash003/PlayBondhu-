import "dart:async";

import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:go_router/go_router.dart";
import "package:google_fonts/google_fonts.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "package:playbondhu/core/constants/app_constants.dart";
import "package:playbondhu/core/router/app_routes.dart";
import "package:playbondhu/core/theme/app_theme.dart";
import "package:playbondhu/features/auth/presentation/providers/auth_notifier.dart";
import "package:playbondhu/features/auth/presentation/utils/auth_error_messages.dart";
import "package:playbondhu/features/auth/presentation/utils/auth_navigation.dart";

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  static const int _otpLength = 6;
  static const int _resendSeconds = 60;

  final List<TextEditingController> _controllers =
      List.generate(_otpLength, (_) => TextEditingController());
  final List<FocusNode> _focusNodes =
      List.generate(_otpLength, (_) => FocusNode());

  Timer? _timer;
  int _secondsLeft = _resendSeconds;
  bool _verifying = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vid = ref.read(authNotifierProvider).verificationId;
      if (vid == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("Start again from sign in."),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppTheme.cardDark,
            ),
          );
          context.go(AppPaths.login);
        }
        return;
      }
      _startResendTimer();
      _focusNodes[0].requestFocus();
    });
  }

  void _startResendTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _code => _controllers.map((c) => c.text).join();

  Future<void> _verify() async {
    if (_verifying) return;
    final code = _code;
    if (code.length != _otpLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(AppStrings.validationOtpIncomplete),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.cardDark,
        ),
      );
      return;
    }

    setState(() => _verifying = true);
    try {
      await ref.read(authNotifierProvider.notifier).verifyOtp(code);
      if (!mounted) return;
      await navigateAfterSignIn(context, ref);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authErrorMessage(e)),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppTheme.cardDark,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  void _onDigitChanged(int index, String value) {
    if (value.length > 1) {
      final last = value.substring(value.length - 1);
      _controllers[index].value = TextEditingValue(
        text: last,
        selection: const TextSelection.collapsed(offset: 1),
      );
      value = last;
    }

    if (value.isNotEmpty && index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }
    if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    if (_code.length == _otpLength) {
      _verify();
    }
    setState(() {});
  }

  Future<void> _resend() async {
    final phone = ref.read(authNotifierProvider).pendingPhoneE164;
    if (phone == null) return;
    try {
      await ref.read(authNotifierProvider.notifier).sendPhoneOtp(phone, resend: true);
      if (mounted) {
        _startResendTimer();
        for (final c in _controllers) {
          c.clear();
        }
        _focusNodes[0].requestFocus();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("A new code has been sent."),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppTheme.cardDark,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authErrorMessage(e)),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppTheme.cardDark,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authUi = ref.watch(authNotifierProvider);
    final phone = authUi.pendingPhoneE164 ?? "";
    final loading = authUi.isLoading || _verifying;

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: loading ? null : () => context.go(AppPaths.login),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: AppInsets.screen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppStrings.authOtpTitle,
                style: GoogleFonts.syne(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                "${AppStrings.authOtpSubtitle}\n$phone",
                style: GoogleFonts.dmSans(
                  fontSize: 15,
                  height: 1.45,
                  color: Colors.white.withValues(alpha: 0.65),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(_otpLength, (i) {
                  return SizedBox(
                    width: 48,
                    child: TextField(
                      controller: _controllers[i],
                      focusNode: _focusNodes[i],
                      enabled: !loading,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.dmSans(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(1),
                      ],
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),
                      onChanged: (v) => _onDigitChanged(i, v),
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: loading ? null : _verify,
                  child: loading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(AppStrings.authVerify),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: _secondsLeft > 0
                    ? Text(
                        "${AppStrings.authResendIn} ${_secondsLeft}s",
                        style: GoogleFonts.dmSans(
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                      )
                    : TextButton(
                        onPressed: loading ? null : _resend,
                        child: Text(
                          AppStrings.authResendOtp,
                          style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w700,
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

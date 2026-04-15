import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:go_router/go_router.dart";
import "package:google_fonts/google_fonts.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "package:playbondhu/core/constants/app_constants.dart";
import "package:playbondhu/core/router/app_routes.dart";
import "package:playbondhu/core/router/role_home_path.dart";
import "package:playbondhu/core/theme/app_theme.dart";
import "package:playbondhu/features/auth/domain/user_role.dart";
import "package:playbondhu/features/auth/presentation/providers/auth_providers.dart";
import "package:playbondhu/features/splash/presentation/widgets/animated_sports_ball.dart";

const Duration _splashDisplayDuration = Duration(milliseconds: 2500);

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _ballController;
  late final Animation<double> _logoOpacity;
  late final Animation<Offset> _logoSlide;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _ballController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    _logoOpacity = CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0, 0.75, curve: Curves.easeOut),
    );
    _logoSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0, 0.85, curve: Curves.easeOutCubic),
      ),
    );

    _logoController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduleExit();
    });
  }

  Future<void> _scheduleExit() async {
    await Future<void>.delayed(_splashDisplayDuration);
    if (!mounted || _navigated) return;

    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser != null) {
      final repo = ref.read(authRepositoryProvider);
      final snap = await repo.userProfileSnapshot(firebaseUser.uid);
      if (!mounted) return;
      setState(() => _navigated = true);
      if (!snap.exists) {
        context.go(AppPaths.register);
        return;
      }
      final role = UserRole.fromFirestore(
        snap.data()?[UserFields.role] as String?,
      );
      context.go(homePathForRole(role));
    } else {
      if (!mounted) return;
      setState(() => _navigated = true);
      context.go(AppPaths.onboarding);
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _ballController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final syneBold = GoogleFonts.syne(
      fontSize: 40,
      fontWeight: FontWeight.w800,
      height: 1.05,
    );

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSportsBall(
                animation: CurvedAnimation(
                  parent: _ballController,
                  curve: Curves.linear,
                ),
                size: 112,
              ),
              const SizedBox(height: AppSpacing.xl),
              FadeTransition(
                opacity: _logoOpacity,
                child: SlideTransition(
                  position: _logoSlide,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Play",
                        style: syneBold.copyWith(color: Colors.white),
                      ),
                      Text(
                        "Bondhu",
                        style: syneBold.copyWith(color: AppTheme.primaryGreen),
                      ),
                    ],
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

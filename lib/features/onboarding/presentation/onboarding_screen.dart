import "package:flutter/material.dart";
import "package:go_router/go_router.dart";
import "package:google_fonts/google_fonts.dart";

import "package:playbondhu/core/constants/app_constants.dart";
import "package:playbondhu/core/router/app_routes.dart";
import "package:playbondhu/core/theme/app_theme.dart";
import "package:playbondhu/features/onboarding/presentation/widgets/onboarding_illustrations.dart";

class _SlideData {
  const _SlideData({
    required this.kind,
    required this.headline,
    required this.subtitle,
  });

  final OnboardingIllustrationKind kind;
  final String headline;
  final String subtitle;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _page = 0;

  static const List<_SlideData> _slides = [
    _SlideData(
      kind: OnboardingIllustrationKind.turf,
      headline: AppStrings.onboardingHeadlineTurf,
      subtitle: AppStrings.onboardingSubtitleTurf,
    ),
    _SlideData(
      kind: OnboardingIllustrationKind.players,
      headline: AppStrings.onboardingHeadlineMatches,
      subtitle: AppStrings.onboardingSubtitleMatches,
    ),
    _SlideData(
      kind: OnboardingIllustrationKind.shop,
      headline: AppStrings.onboardingHeadlineShop,
      subtitle: AppStrings.onboardingSubtitleShop,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goLogin() {
    if (!mounted) return;
    context.go(AppPaths.login);
  }

  void _onNext() {
    if (_page >= _slides.length - 1) {
      _goLogin();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLast = _page == _slides.length - 1;

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: SafeArea(
        child: Padding(
          padding: AppInsets.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _goLogin,
                  child: Text(
                    AppStrings.onboardingSkip,
                    style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.65),
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics: const BouncingScrollPhysics(),
                  onPageChanged: (i) => setState(() => _page = i),
                  itemCount: _slides.length,
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OnboardingIllustration(kind: slide.kind),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          slide.headline,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.syne(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          slide.subtitle,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.dmSans(
                            fontSize: 16,
                            height: 1.45,
                            color: Colors.white.withValues(alpha: 0.68),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final active = i == _page;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: active ? 28 : 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: active
                          ? AppTheme.primaryGreen
                          : Colors.white.withValues(alpha: 0.2),
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _onNext,
                  style: theme.elevatedButtonTheme.style?.copyWith(
                    minimumSize: const WidgetStatePropertyAll(
                      Size(double.infinity, 52),
                    ),
                  ),
                  child: Text(
                    isLast ? AppStrings.onboardingGetStarted : AppStrings.onboardingNext,
                    style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

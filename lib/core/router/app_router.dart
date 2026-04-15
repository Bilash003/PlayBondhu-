import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "package:playbondhu/core/constants/app_constants.dart";
import "package:playbondhu/core/router/app_routes.dart";
import "package:playbondhu/core/router/go_router_refresh.dart";
import "package:playbondhu/core/router/role_home_path.dart";
import "package:playbondhu/features/auth/domain/user_role.dart";
import "package:playbondhu/features/auth/presentation/providers/auth_providers.dart";
import "package:playbondhu/features/auth/presentation/screens/login_screen.dart";
import "package:playbondhu/features/auth/presentation/screens/otp_screen.dart";
import "package:playbondhu/features/auth/presentation/screens/register_screen.dart";
import "package:playbondhu/features/onboarding/presentation/onboarding_screen.dart";
import "package:playbondhu/features/splash/presentation/splash_screen.dart";
import "package:playbondhu/shared/widgets/route_placeholder_screen.dart";

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ref.watch(goRouterRefreshProvider);

  return GoRouter(
    initialLocation: AppPaths.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(currentUserProvider);
      final profile = ref.read(currentAppUserProvider);

      if (auth.isLoading) {
        if (state.matchedLocation != AppPaths.splash) {
          return AppPaths.splash;
        }
        return null;
      }

      if (auth.hasError) {
        if (_isPublicPath(state.matchedLocation)) return null;
        return AppPaths.login;
      }

      final user = auth.valueOrNull;

      if (user != null && profile.isLoading) {
        return null;
      }

      if (profile.hasError) {
        if (_isPublicPath(state.matchedLocation)) return null;
        return AppPaths.login;
      }

      final appUser = profile.valueOrNull;
      final role = appUser?.role ?? UserRole.player;

      if (user == null) {
        if (state.matchedLocation == AppPaths.register) {
          return AppPaths.login;
        }
        if (state.matchedLocation == AppPaths.splash ||
            state.matchedLocation == AppPaths.onboarding) {
          return null;
        }
        if (_isPublicPath(state.matchedLocation)) return null;
        return AppPaths.login;
      }

      if (appUser != null && !appUser.hasFirestoreProfile) {
        if (state.matchedLocation == AppPaths.register) return null;
        if (state.matchedLocation == AppPaths.otp) {
          return AppPaths.register;
        }
        return AppPaths.register;
      }

      if (appUser != null &&
          appUser.hasFirestoreProfile &&
          state.matchedLocation == AppPaths.otp) {
        return homePathForRole(role);
      }

      if (state.matchedLocation == AppPaths.splash) {
        return null;
      }

      if (state.matchedLocation == AppPaths.onboarding) {
        return homePathForRole(role);
      }

      if (_isAuthGatePath(state.matchedLocation)) {
        return homePathForRole(role);
      }

      if (!_isRoleAllowed(role, state.matchedLocation)) {
        return homePathForRole(role);
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppPaths.splash,
        name: AppRouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppPaths.onboarding,
        name: AppRouteNames.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppPaths.login,
        name: AppRouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppPaths.otp,
        name: AppRouteNames.otp,
        builder: (context, state) => const OtpScreen(),
      ),
      GoRoute(
        path: AppPaths.register,
        name: AppRouteNames.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppPaths.forgotPassword,
        name: AppRouteNames.forgotPassword,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.forgotPassword,
        ),
      ),
      GoRoute(
        path: AppPaths.home,
        name: AppRouteNames.home,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.home,
        ),
      ),
      GoRoute(
        path: AppPaths.search,
        name: AppRouteNames.search,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.search,
        ),
      ),
      GoRoute(
        path: AppPaths.turfDetailPattern,
        name: AppRouteNames.turfDetail,
        builder: (context, state) {
          final id = state.pathParameters["turfId"] ?? "";
          return RoutePlaceholderScreen(
            title: "${AppRouteTitles.turfDetail} · $id",
          );
        },
      ),
      GoRoute(
        path: AppPaths.bookingPattern,
        name: AppRouteNames.booking,
        builder: (context, state) {
          final id = state.pathParameters["turfId"] ?? "";
          return RoutePlaceholderScreen(
            title: "${AppRouteTitles.booking} · $id",
          );
        },
      ),
      GoRoute(
        path: AppPaths.myBookings,
        name: AppRouteNames.myBookings,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.myBookings,
        ),
      ),
      GoRoute(
        path: AppPaths.bookingDetailPattern,
        name: AppRouteNames.bookingDetail,
        builder: (context, state) {
          final id = state.pathParameters["bookingId"] ?? "";
          return RoutePlaceholderScreen(
            title: "${AppRouteTitles.bookingDetail} · $id",
          );
        },
      ),
      GoRoute(
        path: AppPaths.profile,
        name: AppRouteNames.profile,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.profile,
        ),
      ),
      GoRoute(
        path: AppPaths.editProfile,
        name: AppRouteNames.editProfile,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.editProfile,
        ),
      ),
      GoRoute(
        path: AppPaths.settings,
        name: AppRouteNames.settings,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.settings,
        ),
      ),
      GoRoute(
        path: AppPaths.notifications,
        name: AppRouteNames.notifications,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.notifications,
        ),
      ),
      GoRoute(
        path: AppPaths.bondhubot,
        name: AppRouteNames.bondhubot,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.bondhubot,
        ),
      ),
      GoRoute(
        path: AppPaths.checkout,
        name: AppRouteNames.checkout,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.checkout,
        ),
      ),
      GoRoute(
        path: AppPaths.turfOwnerDashboard,
        name: AppRouteNames.turfOwnerDashboard,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.turfOwnerDashboard,
        ),
      ),
      GoRoute(
        path: AppPaths.turfOwnerTurfs,
        name: AppRouteNames.turfOwnerTurfs,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.turfOwnerTurfs,
        ),
      ),
      GoRoute(
        path: AppPaths.turfOwnerTurfEditorPattern,
        name: AppRouteNames.turfOwnerTurfEditor,
        builder: (context, state) {
          final id = state.pathParameters["turfId"] ?? "";
          return RoutePlaceholderScreen(
            title: "${AppRouteTitles.turfOwnerTurfEditor} · $id",
          );
        },
      ),
      GoRoute(
        path: AppPaths.turfOwnerBookings,
        name: AppRouteNames.turfOwnerBookings,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.turfOwnerBookings,
        ),
      ),
      GoRoute(
        path: AppPaths.vendorDashboard,
        name: AppRouteNames.vendorDashboard,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.vendorDashboard,
        ),
      ),
      GoRoute(
        path: AppPaths.vendorProducts,
        name: AppRouteNames.vendorProducts,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.vendorProducts,
        ),
      ),
      GoRoute(
        path: AppPaths.vendorOrders,
        name: AppRouteNames.vendorOrders,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.vendorOrders,
        ),
      ),
      GoRoute(
        path: AppPaths.adminDashboard,
        name: AppRouteNames.adminDashboard,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.adminDashboard,
        ),
      ),
      GoRoute(
        path: AppPaths.adminUsers,
        name: AppRouteNames.adminUsers,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.adminUsers,
        ),
      ),
      GoRoute(
        path: AppPaths.adminTurfs,
        name: AppRouteNames.adminTurfs,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.adminTurfs,
        ),
      ),
      GoRoute(
        path: AppPaths.adminVendors,
        name: AppRouteNames.adminVendors,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: AppRouteTitles.adminVendors,
        ),
      ),
    ],
  );
});

bool _isPublicPath(String location) {
  return location == AppPaths.splash ||
      location == AppPaths.onboarding ||
      location == AppPaths.login ||
      location == AppPaths.otp ||
      location == AppPaths.forgotPassword;
}

bool _isAuthGatePath(String location) {
  return location == AppPaths.login ||
      location == AppPaths.register ||
      location == AppPaths.forgotPassword ||
      location == AppPaths.otp;
}

bool _isSharedAuthenticatedPath(String location) {
  if (location == AppPaths.settings ||
      location == AppPaths.notifications ||
      location == AppPaths.checkout) {
    return true;
  }
  if (location == AppPaths.profile ||
      location.startsWith("${AppPaths.profile}/")) {
    return true;
  }
  return false;
}

bool _isAdminPath(String location) => location.startsWith("/admin");

bool _isVendorPath(String location) => location.startsWith("/vendor");

bool _isOwnerPath(String location) => location.startsWith("/owner");

bool _isPlayerMainPath(String location) {
  if (location == AppPaths.home ||
      location == AppPaths.search ||
      location == AppPaths.myBookings ||
      location == AppPaths.bondhubot) {
    return true;
  }
  if (location.startsWith("/turfs/")) return true;
  if (location.startsWith("/booking/")) return true;
  if (location.startsWith("/bookings/")) return true;
  return false;
}

bool _isRoleAllowed(UserRole role, String location) {
  if (_isPublicPath(location) || _isAuthGatePath(location)) {
    return true;
  }
  if (_isSharedAuthenticatedPath(location)) {
    return true;
  }

  switch (role) {
    case UserRole.admin:
      return true;
    case UserRole.player:
      if (_isOwnerPath(location) || _isVendorPath(location) || _isAdminPath(location)) {
        return false;
      }
      return true;
    case UserRole.turfOwner:
      if (_isVendorPath(location) || _isAdminPath(location)) return false;
      if (_isOwnerPath(location) || _isSharedAuthenticatedPath(location)) {
        return true;
      }
      if (_isPlayerMainPath(location)) return false;
      return false;
    case UserRole.vendor:
      if (_isOwnerPath(location) || _isAdminPath(location)) return false;
      if (_isVendorPath(location) || _isSharedAuthenticatedPath(location)) {
        return true;
      }
      if (_isPlayerMainPath(location)) return false;
      return false;
  }
}

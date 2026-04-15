import "package:playbondhu/core/router/app_routes.dart";
import "package:playbondhu/features/auth/domain/user_role.dart";

/// Role-based default home used after splash, auth, and guard redirects.
String homePathForRole(UserRole role) => switch (role) {
      UserRole.player => AppPaths.home,
      UserRole.turfOwner => AppPaths.turfOwnerDashboard,
      UserRole.vendor => AppPaths.vendorDashboard,
      UserRole.admin => AppPaths.adminDashboard,
    };

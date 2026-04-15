import "package:playbondhu/core/constants/app_constants.dart";

enum UserRole {
  player,
  turfOwner,
  vendor,
  admin;

  static UserRole fromFirestore(String? raw) {
    switch (raw) {
      case AppStrings.roleTurfOwner:
        return UserRole.turfOwner;
      case AppStrings.roleVendor:
        return UserRole.vendor;
      case AppStrings.roleAdmin:
        return UserRole.admin;
      case AppStrings.rolePlayer:
      default:
        return UserRole.player;
    }
  }

  String toFirestore() => switch (this) {
        UserRole.player => AppStrings.rolePlayer,
        UserRole.turfOwner => AppStrings.roleTurfOwner,
        UserRole.vendor => AppStrings.roleVendor,
        UserRole.admin => AppStrings.roleAdmin,
      };
}

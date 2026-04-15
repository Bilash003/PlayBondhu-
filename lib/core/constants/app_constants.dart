import "package:flutter/material.dart";

/// Firestore top-level collection names used across the app.
abstract final class FirestoreCollections {
  static const users = "users";
  static const turfs = "turfs";
  static const bookings = "bookings";
  static const payments = "payments";
  static const vendors = "vendors";
  static const vendorProducts = "vendor_products";
  static const notifications = "notifications";
  static const chats = "chats";
  static const reviews = "reviews";
  static const fcmTokens = "fcm_tokens";
  static const adminAuditLog = "admin_audit_log";
}

/// User profile field keys (align with security rules and Cloud Functions).
abstract final class UserFields {
  /// Duplicates document id for queries / security rules convenience.
  static const uid = "uid";
  static const role = "role";
  static const displayName = "displayName";
  static const email = "email";
  static const phone = "phone";
  static const photoUrl = "photoUrl";
  static const createdAt = "createdAt";
  static const updatedAt = "updatedAt";
  static const profileComplete = "profileComplete";
}

/// Product-facing copy and validation messages.
abstract final class AppStrings {
  static const appName = "PlayBondhu";

  static const authSignInFailed = "Unable to sign in. Check your details and try again.";
  static const authSignUpFailed = "Unable to create your account. Try again.";
  static const authPasswordResetSent = "If an account exists for that email, a reset link is on the way.";
  static const authSessionExpired = "Your session expired. Sign in again.";
  static const networkUnavailable = "No connection. Check your internet and try again.";

  static const validationEmailInvalid = "Enter a valid email address.";
  static const validationPasswordTooShort = "Use at least 8 characters.";
  static const validationPhoneInvalid = "Enter a valid Bangladesh mobile number.";
  static const validationRequired = "This field is required.";
  static const validationOtpIncomplete = "Enter the 6-digit code.";
  static const validationNameInvalid = "Enter your name (at least 2 characters).";

  static const authSendOtp = "Send OTP";
  static const authSignInWithGoogle = "Continue with Google";
  static const authVerify = "Verify";
  static const authResendOtp = "Resend code";
  static const authResendIn = "Resend in";
  static const authSignInTitle = "Sign in";
  static const authCreateAccountTitle = "Create account";
  static const authToggleSignIn = "Already have an account? Sign in";
  static const authToggleRegister = "New here? Create account";
  static const authPhoneHint = "1XXXXXXXXX";
  static const authOtpTitle = "Enter verification code";
  static const authOtpSubtitle = "We sent a 6-digit code to";
  static const authRegisterTitle = "Complete your profile";
  static const authRegisterSubtitle =
      "Tell us a bit about you. You can update this later in settings.";
  static const authFieldName = "Full name";
  static const authFieldEmail = "Email (optional)";
  static const authFieldPhone = "Mobile number";
  static const authRolePlayer = "Player";
  static const authRoleTurfOwner = "Turf owner";
  static const authRoleVendor = "Vendor";
  static const authRolePlayerDesc = "Book turfs and join matches.";
  static const authRoleTurfOwnerDesc = "List and manage your venues.";
  static const authRoleVendorDesc = "Sell sports gear to the community.";
  static const authAddPhoto = "Add photo";
  static const authChangePhoto = "Change photo";
  static const authContinue = "Continue";
  static const authGoogleCancelled = "Google sign-in was cancelled.";
  static const authInvalidCredential = "That code is incorrect or expired. Try again.";

  static const bookingSlotUnavailable = "That slot is no longer available.";
  static const paymentNotCompleted = "Payment was not completed.";

  static const onboardingHeadlineTurf = "Find & Book Turfs";
  static const onboardingSubtitleTurf =
      "Discover quality futsal and football turfs near you and reserve your slot in seconds.";

  static const onboardingHeadlineMatches = "Join Open Matches";
  static const onboardingSubtitleMatches =
      "Meet players in your area, jump into pickup games, and keep your squad active.";

  static const onboardingHeadlineShop = "Shop Sports Gear";
  static const onboardingSubtitleShop =
      "Browse trusted vendors for boots, kits, and equipment — all in one place.";

  static const onboardingNext = "Next";
  static const onboardingSkip = "Skip";
  static const onboardingGetStarted = "Get Started";

  static const rolePlayer = "player";
  static const roleTurfOwner = "turf_owner";
  static const roleVendor = "vendor";
  static const roleAdmin = "admin";
}

/// Shell screen titles aligned with [AppRouteNames] until feature UIs land.
abstract final class AppRouteTitles {
  static const splash = "Splash";
  static const onboarding = "Onboarding";
  static const login = "Sign in";
  static const otp = "Verification";
  static const register = "Create account";
  static const forgotPassword = "Forgot password";

  static const home = "Home";
  static const search = "Search";
  static const turfDetail = "Turf";
  static const booking = "Book";
  static const myBookings = "My bookings";
  static const bookingDetail = "Booking";

  static const profile = "Profile";
  static const editProfile = "Edit profile";
  static const settings = "Settings";
  static const notifications = "Notifications";
  static const bondhubot = "BondhuBot";
  static const checkout = "Checkout";

  static const turfOwnerDashboard = "Owner dashboard";
  static const turfOwnerTurfs = "Your turfs";
  static const turfOwnerTurfEditor = "Edit turf";
  static const turfOwnerBookings = "Owner bookings";

  static const vendorDashboard = "Vendor dashboard";
  static const vendorProducts = "Products";
  static const vendorOrders = "Orders";

  static const adminDashboard = "Admin";
  static const adminUsers = "Users";
  static const adminTurfs = "Turfs";
  static const adminVendors = "Vendors";
}

/// Spacing scale (8px grid).
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Corner radii for cards, inputs, and sheets.
abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

/// Standard horizontal padding for screens.
abstract final class AppInsets {
  static const EdgeInsets screenHorizontal = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
  );

  static const EdgeInsets screen = EdgeInsets.all(AppSpacing.md);
}

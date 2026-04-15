import "package:firebase_auth/firebase_auth.dart";

import "package:playbondhu/core/constants/app_constants.dart";

String authErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case "invalid-verification-code":
      case "session-expired":
        return AppStrings.authInvalidCredential;
      case "invalid-phone-number":
      case "missing-phone-number":
        return AppStrings.validationPhoneInvalid;
      case "too-many-requests":
        return "Too many attempts. Wait a moment and try again.";
      case "network-request-failed":
        return AppStrings.networkUnavailable;
      case "google-sign-in-aborted":
        return AppStrings.authGoogleCancelled;
      default:
        return error.message?.trim().isNotEmpty == true
            ? error.message!
            : AppStrings.authSignInFailed;
    }
  }
  return AppStrings.authSignInFailed;
}

import "dart:io";

import "package:firebase_auth/firebase_auth.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "package:playbondhu/features/auth/data/auth_repository.dart";
import "package:playbondhu/features/auth/domain/user_role.dart";
import "package:playbondhu/features/auth/presentation/providers/auth_providers.dart";

class AuthUiState {
  const AuthUiState({
    this.isLoading = false,
    this.verificationId,
    this.resendToken,
    this.pendingPhoneE164,
  });

  final bool isLoading;
  final String? verificationId;
  final int? resendToken;
  final String? pendingPhoneE164;

  AuthUiState copyWith({
    bool? isLoading,
    String? verificationId,
    int? resendToken,
    String? pendingPhoneE164,
    bool clearOtpSession = false,
  }) {
    if (clearOtpSession) {
      return AuthUiState(isLoading: isLoading ?? this.isLoading);
    }
    return AuthUiState(
      isLoading: isLoading ?? this.isLoading,
      verificationId: verificationId ?? this.verificationId,
      resendToken: resendToken ?? this.resendToken,
      pendingPhoneE164: pendingPhoneE164 ?? this.pendingPhoneE164,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthUiState> {
  AuthNotifier(this._repository) : super(const AuthUiState());

  final AuthRepository _repository;

  void clearOtpSession() {
    state = state.copyWith(clearOtpSession: true);
  }

  Future<PhoneOtpSendResult> sendPhoneOtp(
    String phoneE164, {
    bool resend = false,
  }) async {
    final token = resend ? state.resendToken : null;
    state = state.copyWith(isLoading: true);
    try {
      final result = await _repository.signInWithPhone(
        phoneE164,
        forceResendingToken: token,
      );
      if (result.alreadySignedIn) {
        state = state.copyWith(isLoading: false);
        return result;
      }
      state = state.copyWith(
        isLoading: false,
        verificationId: result.verificationId,
        resendToken: result.resendToken,
        pendingPhoneE164: phoneE164,
      );
      return result;
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> verifyOtp(String smsCode) async {
    final vid = state.verificationId;
    if (vid == null) {
      throw StateError("No active phone verification session.");
    }
    state = state.copyWith(isLoading: true);
    try {
      await _repository.verifyOtp(vid, smsCode);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> signInWithGoogle() async {
    state = state.copyWith(isLoading: true);
    try {
      await _repository.signInWithGoogle();
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> completeRegistration({
    required String displayName,
    required String phoneE164,
    required UserRole role,
    String? email,
    File? photoFile,
  }) async {
    final uid = _repository.firebaseUser?.uid ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw StateError("Not signed in.");
    }
    state = state.copyWith(isLoading: true);
    try {
      await _repository.createUserProfile(
        uid: uid,
        displayName: displayName,
        phoneE164: phoneE164,
        role: role,
        email: email,
        photoFile: photoFile,
      );
      state = state.copyWith(isLoading: false);
      clearOtpSession();
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthUiState>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});

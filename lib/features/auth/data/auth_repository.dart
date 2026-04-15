import "dart:async";
import "dart:io" show File;

import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_storage/firebase_storage.dart";
import "package:flutter/foundation.dart"
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import "package:google_sign_in/google_sign_in.dart";

import "package:playbondhu/core/constants/app_constants.dart";
import "package:playbondhu/features/auth/domain/user_role.dart";

/// Result of starting phone verification (may auto-complete on some devices).
class PhoneOtpSendResult {
  const PhoneOtpSendResult({
    required this.alreadySignedIn,
    this.verificationId,
    this.resendToken,
  });

  final bool alreadySignedIn;
  final String? verificationId;
  final int? resendToken;
}

class AuthRepository {
  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance,
        _googleSignIn = googleSignIn ??
            GoogleSignIn(
              scopes: const ["email", "profile"],
            );

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final GoogleSignIn _googleSignIn;

  User? get firebaseUser => _auth.currentUser;

  /// Sends SMS OTP to [phoneE164] (e.g. +8801XXXXXXXXX).
  Future<PhoneOtpSendResult> signInWithPhone(
    String phoneE164, {
    int? forceResendingToken,
  }) async {
    final completer = Completer<PhoneOtpSendResult>();

    await _auth.verifyPhoneNumber(
      phoneNumber: phoneE164,
      verificationCompleted: (PhoneAuthCredential credential) async {
        try {
          await _auth.signInWithCredential(credential);
          if (!completer.isCompleted) {
            completer.complete(const PhoneOtpSendResult(alreadySignedIn: true));
          }
        } catch (e) {
          if (!completer.isCompleted) {
            completer.completeError(e);
          }
        }
      },
      verificationFailed: (FirebaseAuthException e) {
        if (!completer.isCompleted) {
          completer.completeError(e);
        }
      },
      codeSent: (String verificationId, int? resendToken) {
        if (!completer.isCompleted) {
          completer.complete(
            PhoneOtpSendResult(
              alreadySignedIn: false,
              verificationId: verificationId,
              resendToken: resendToken,
            ),
          );
        }
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
      forceResendingToken: forceResendingToken,
      timeout: const Duration(seconds: 120),
    );

    return completer.future;
  }

  /// Completes phone sign-in after the user enters the SMS code.
  Future<UserCredential> verifyOtp(String verificationId, String smsCode) {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode.trim(),
    );
    return _auth.signInWithCredential(credential);
  }

  Future<UserCredential> signInWithGoogle() async {
    final useGoogleSignInPlugin = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);

    if (useGoogleSignInPlugin) {
      final account = await _googleSignIn.signIn();
      if (account == null) {
        throw FirebaseAuthException(
          code: "google-sign-in-aborted",
          message: AppStrings.authGoogleCancelled,
        );
      }
      final googleAuth = await account.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );
      return _auth.signInWithCredential(credential);
    }

    return _auth.signInWithProvider(GoogleAuthProvider());
  }

  Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  /// Whether `users/{uid}` exists (registration completed at least once).
  Future<bool> userProfileExists(String uid) async {
    final snap = await _firestore
        .collection(FirestoreCollections.users)
        .doc(uid)
        .get();
    return snap.exists;
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> userProfileSnapshot(
    String uid,
  ) {
    return _firestore
        .collection(FirestoreCollections.users)
        .doc(uid)
        .get();
  }

  Future<String?> getUserRole(String uid) async {
    final doc = await _firestore
        .collection(FirestoreCollections.users)
        .doc(uid)
        .get();
    final data = doc.data();
    if (data == null) return null;
    return data[UserFields.role] as String?;
  }

  /// Creates or updates `users/{uid}` with uid, name, phone, email, role, timestamps, optional photo.
  Future<void> createUserProfile({
    required String uid,
    required String displayName,
    required String phoneE164,
    required UserRole role,
    String? email,
    File? photoFile,
  }) async {
    String? photoUrl;
    if (photoFile != null) {
      final ref = _storage.ref().child("users/$uid/profile.jpg");
      await ref.putFile(
        photoFile,
        SettableMetadata(contentType: "image/jpeg"),
      );
      photoUrl = await ref.getDownloadURL();
    }

    final emailTrim = email?.trim();
    final emailValue =
        (emailTrim == null || emailTrim.isEmpty) ? null : emailTrim;

    final docRef =
        _firestore.collection(FirestoreCollections.users).doc(uid);
    final existing = await docRef.get();

    final payload = <String, dynamic>{
      UserFields.uid: uid,
      UserFields.displayName: displayName.trim(),
      UserFields.phone: phoneE164,
      UserFields.role: role.toFirestore(),
      UserFields.email: emailValue,
      UserFields.profileComplete: true,
      UserFields.updatedAt: FieldValue.serverTimestamp(),
    };
    if (photoUrl != null) {
      payload[UserFields.photoUrl] = photoUrl;
    }
    if (!existing.exists) {
      payload[UserFields.createdAt] = FieldValue.serverTimestamp();
    }

    await docRef.set(payload, SetOptions(merge: true));

    await _auth.currentUser?.updateDisplayName(displayName.trim());
    if (photoUrl != null) {
      await _auth.currentUser?.updatePhotoURL(photoUrl);
    }
  }
}

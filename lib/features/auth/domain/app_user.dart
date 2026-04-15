import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart" as firebase_auth;

import "package:playbondhu/core/constants/app_constants.dart";
import "package:playbondhu/features/auth/domain/user_role.dart";

class AppUser {
  const AppUser({
    required this.uid,
    required this.role,
    required this.hasFirestoreProfile,
    required this.profileComplete,
    this.email,
    this.displayName,
    this.phone,
    this.photoUrl,
  });

  final String uid;
  final UserRole role;
  /// `true` when `users/{uid}` exists in Firestore (any registration data).
  final bool hasFirestoreProfile;
  /// `true` when onboarding fields are considered complete (see Firestore `profileComplete`).
  final bool profileComplete;
  final String? email;
  final String? displayName;
  final String? phone;
  final String? photoUrl;

  factory AppUser.fromFirebaseUserAndDoc(
    firebase_auth.User firebaseUser,
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    if (!doc.exists || doc.data() == null) {
      return AppUser(
        uid: firebaseUser.uid,
        email: firebaseUser.email,
        displayName: firebaseUser.displayName,
        role: UserRole.player,
        hasFirestoreProfile: false,
        profileComplete: false,
      );
    }

    final data = doc.data()!;
    final profileComplete =
        (data[UserFields.profileComplete] as bool?) ?? true;
    return AppUser(
      uid: firebaseUser.uid,
      email: (data[UserFields.email] as String?) ?? firebaseUser.email,
      displayName: (data[UserFields.displayName] as String?) ??
          firebaseUser.displayName,
      phone: data[UserFields.phone] as String?,
      photoUrl: (data[UserFields.photoUrl] as String?) ?? firebaseUser.photoURL,
      role: UserRole.fromFirestore(data[UserFields.role] as String?),
      hasFirestoreProfile: true,
      profileComplete: profileComplete,
    );
  }
}

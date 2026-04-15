import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "package:playbondhu/core/constants/app_constants.dart";
import "package:playbondhu/features/auth/data/auth_repository.dart";
import "package:playbondhu/features/auth/domain/app_user.dart";

part "auth_providers.g.dart";

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

@Riverpod(keepAlive: true)
Stream<User?> currentUser(CurrentUserRef ref) {
  return FirebaseAuth.instance.authStateChanges();
}

@Riverpod(keepAlive: true)
Stream<AppUser?> currentAppUser(CurrentAppUserRef ref) {
  return FirebaseAuth.instance.authStateChanges().asyncExpand((user) {
    if (user == null) {
      return Stream<AppUser?>.value(null);
    }
    return FirebaseFirestore.instance
        .collection(FirestoreCollections.users)
        .doc(user.uid)
        .snapshots()
        .map((doc) => AppUser.fromFirebaseUserAndDoc(user, doc));
  });
}

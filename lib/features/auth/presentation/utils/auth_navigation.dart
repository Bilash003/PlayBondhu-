import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "package:playbondhu/core/constants/app_constants.dart";
import "package:playbondhu/core/router/app_routes.dart";
import "package:playbondhu/core/router/role_home_path.dart";
import "package:playbondhu/features/auth/domain/user_role.dart";
import "package:playbondhu/features/auth/presentation/providers/auth_providers.dart";

/// After Firebase Auth succeeds: if `users/{uid}` exists → home by role; else → register.
Future<void> navigateAfterSignIn(BuildContext context, WidgetRef ref) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null || !context.mounted) return;

  final repo = ref.read(authRepositoryProvider);
  final snap = await repo.userProfileSnapshot(uid);

  if (!context.mounted) return;

  if (!snap.exists) {
    context.go(AppPaths.register);
    return;
  }

  final data = snap.data();
  final role = UserRole.fromFirestore(data?[UserFields.role] as String?);
  context.go(homePathForRole(role));
}

import "package:flutter/foundation.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "package:playbondhu/features/auth/presentation/providers/auth_providers.dart";

/// Notifies [GoRouter] when auth or profile streams emit so redirects re-run.
final goRouterRefreshProvider = Provider<GoRouterRefresh>((ref) {
  final refresh = GoRouterRefresh();
  ref.onDispose(refresh.dispose);
  ref.listen(
    currentUserProvider,
    (previous, next) => refresh.notify(),
    fireImmediately: true,
  );
  ref.listen(
    currentAppUserProvider,
    (previous, next) => refresh.notify(),
    fireImmediately: true,
  );
  return refresh;
});

class GoRouterRefresh extends ChangeNotifier {
  void notify() => notifyListeners();
}

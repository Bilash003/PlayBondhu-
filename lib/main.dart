import "package:firebase_core/firebase_core.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "package:playbondhu/core/constants/app_constants.dart";
import "package:playbondhu/core/router/app_router.dart";
import "package:playbondhu/core/theme/app_theme.dart";
import "package:playbondhu/firebase_options.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kDebugMode && !DefaultFirebaseOptions.isConfigured) {
    debugPrint(
      "PlayBondhu: Firebase is not configured. Run `flutterfire configure` "
      "from the project root (see comment in lib/firebase_options.dart).",
    );
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on FirebaseException catch (e, st) {
    debugPrint("Firebase.initializeApp failed: $e\n$st");
    rethrow;
  }

  runApp(const ProviderScope(child: PlayBondhuApp()));
}

class PlayBondhuApp extends ConsumerWidget {
  const PlayBondhuApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: AppStrings.appName,
      theme: AppTheme.dark,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}

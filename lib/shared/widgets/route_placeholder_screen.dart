import "package:flutter/material.dart";

import "package:playbondhu/core/theme/app_theme.dart";

/// Minimal shell used until feature screens are implemented.
class RoutePlaceholderScreen extends StatelessWidget {
  const RoutePlaceholderScreen({
    required this.title,
    super.key,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      backgroundColor: AppTheme.backgroundDark,
    );
  }
}

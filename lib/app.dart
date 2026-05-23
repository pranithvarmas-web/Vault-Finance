import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'navigation/navigation_service.dart';
import 'navigation/routes.dart';

class VaultApp extends StatelessWidget {
  const VaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vault',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      navigatorKey: NavigationService().navigatorKey,
      onGenerateRoute: Routes.onGenerateRoute,
      initialRoute: Routes.splash,
    );
  }
}

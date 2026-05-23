import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/locator.dart';
import '../modules/auth/bloc/auth_bloc.dart';
import '../modules/auth/views/auth_screen.dart';
import '../modules/chat/bloc/chat_bloc.dart';
import '../modules/home/bloc/home_bloc.dart';
import '../modules/home/views/home_screen.dart';
import '../modules/missions/bloc/missions_bloc.dart';
import '../modules/onboarding/bloc/onboarding_bloc.dart';
import '../modules/onboarding/views/onboarding_screen.dart';
import '../modules/splash/views/splash_screen.dart';

class Routes {
  Routes._();

  static const String splash     = '/splash';
  static const String auth       = '/auth';
  static const String onboarding = '/onboarding';
  static const String home       = '/home';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case auth:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => AuthBloc(repository: Locator.auth),
            child: const AuthScreen(),
          ),
        );

      case onboarding:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => OnboardingBloc(
              repository: Locator.onboarding,
              existingProfile: Locator.session.profile,
            ),
            child: const OnboardingScreen(),
          ),
        );

      case home:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => HomeBloc(repository: Locator.home)
                  ..add(const HomeDashboardLoaded()),
              ),
              BlocProvider(
                create: (_) => MissionsBloc(repository: Locator.missions)
                  ..add(const MissionLoadRequested()),
              ),
              BlocProvider(
                create: (_) => ChatBloc(repository: Locator.chat),
              ),
            ],
            child: const HomeScreen(),
          ),
        );

      default:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
    }
  }
}

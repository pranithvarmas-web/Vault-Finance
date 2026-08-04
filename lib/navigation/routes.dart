import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/di/injection.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/views/auth_screen.dart';
import '../features/chat/presentation/bloc/chat_bloc.dart';
import '../features/dashboard/presentation/bloc/home_bloc.dart';
import '../features/dashboard/presentation/views/home_screen.dart';
import '../features/onboarding/presentation/bloc/onboarding_bloc.dart';
import '../features/onboarding/presentation/views/onboarding_screen.dart';
import '../features/missions/presentation/bloc/missions_bloc.dart';
import '../features/splash/presentation/views/splash_screen.dart';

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
            create: (_) => getIt<AuthBloc>(),
            child: const AuthScreen(),
          ),
        );

      case onboarding:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => getIt<OnboardingBloc>(),
            child: const OnboardingScreen(),
          ),
        );

      case home:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => getIt<HomeBloc>()..add(const HomeDashboardLoaded()),
              ),
              BlocProvider(
                create: (_) => getIt<MissionsBloc>()
                  ..add(const MissionLoadRequested()),
              ),
              BlocProvider(
                create: (_) => getIt<ChatBloc>(),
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

import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/financial_session.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../features/auth/domain/usecases/restore_session.dart';
import '../../../../navigation/navigation_service.dart';
import '../../../../navigation/routes.dart';
import '../../../../shared/data/datasources/local_storage_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<double> _scaleUp;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scaleUp = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    if (!mounted) return;

    AnalyticsService.instance.appOpen();

    // 1. Restore Supabase session (non-null = was previously logged in)
    final user = await getIt<RestoreSession>()(const NoParams());

    if (user == null) {
      // Not authenticated — go to login
      NavigationService().replaceTo(Routes.auth);
      return;
    }

    // 2. Authenticated — first-timers go to onboarding, returning users go home
    final hasCompletedOnboarding =
        getIt<LocalStorageService>().isOnboardingComplete(user.id);
    final dest =
        (getIt<FinancialSession>().profile != null || hasCompletedOnboarding)
            ? Routes.home
            : Routes.onboarding;
    NavigationService().replaceTo(dest);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: FadeTransition(
          opacity: _fadeIn,
          child: ScaleTransition(
            scale: _scaleUp,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.gold, width: 2),
                  ),
                  child: const Icon(
                    Icons.shield_rounded,
                    color: AppColors.gold,
                    size: 44,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Vault',
                  style: AppTextStyles.h1.copyWith(letterSpacing: 4),
                ),
                const SizedBox(height: 8),
                const Text('Your personal CFO', style: AppTextStyles.bodyM),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

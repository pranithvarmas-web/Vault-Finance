import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/financial_session.dart';
import '../../../../navigation/navigation_service.dart';
import '../../../../shared/data/datasources/local_storage_service.dart';
import '../../../../navigation/routes.dart';
import '../bloc/auth_bloc.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          final hasCompletedOnboarding =
              getIt<LocalStorageService>().isOnboardingComplete(state.userId);
          final dest = (getIt<FinancialSession>().profile != null ||
                  hasCompletedOnboarding)
              ? Routes.home
              : Routes.onboarding;
          NavigationService().pushAndClearStack(dest);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  _Logo(),
                  const SizedBox(height: 24),
                  const Text(
                    'Your personal CFO',
                    style: AppTextStyles.h3,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Get a Vault Score, weekly financial missions,\nand AI-powered advice — personalised to you.',
                    style: AppTextStyles.bodyM,
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(flex: 3),
                  if (state is AuthError) ...[
                    _ErrorBanner(state.message),
                    const SizedBox(height: 16),
                  ],
                  _GoogleSignInButton(
                    isLoading: state is AuthLoading,
                    onTap: () => context
                        .read<AuthBloc>()
                        .add(const AuthGoogleSignInRequested()),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'By continuing, you agree to our Terms of Service\nand Privacy Policy.',
                    style: AppTextStyles.bodyS,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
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
      ],
    );
  }
}

class _GoogleSignInButton extends StatelessWidget {
  const _GoogleSignInButton({required this.isLoading, required this.onTap});
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isLoading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          disabledBackgroundColor: Colors.white54,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.gold,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _GoogleLogo(),
                  const SizedBox(width: 12),
                  const Text(
                    'Continue with Google',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _GoogleLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 22,
      height: 22,
      child: _GoogleIcon(),
    );
  }
}

class _GoogleIcon extends StatelessWidget {
  const _GoogleIcon();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GoogleLogoPainter(),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;

    // Blue arc (top-right)
    _drawArc(canvas, cx, cy, r, -0.3, 1.9, const Color(0xFF4285F4));
    // Red arc (top-left)
    _drawArc(canvas, cx, cy, r, 3.6, 2.0, const Color(0xFFEA4335));
    // Yellow arc (bottom-left)
    _drawArc(canvas, cx, cy, r, 5.6, 1.2, const Color(0xFFFBBC05));
    // Green arc (bottom-right)
    _drawArc(canvas, cx, cy, r, 6.8, 0.8, const Color(0xFF34A853));

    // White center
    canvas.drawCircle(
      Offset(cx, cy),
      r * 0.58,
      Paint()..color = Colors.white,
    );

    // Blue right bar
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = size.width * 0.28
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cx, cy),
      Offset(size.width, cy),
      barPaint,
    );
  }

  void _drawArc(Canvas canvas, double cx, double cy, double r,
      double startAngle, double sweepAngle, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.42;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.79),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner(this.message);
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.dangerDim,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.danger.withAlpha(80)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.danger, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message,
                style:
                    AppTextStyles.bodyS.copyWith(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}

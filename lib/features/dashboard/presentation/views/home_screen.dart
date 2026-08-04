import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/services/analytics_service.dart';
// Cross-feature tabs — hosted by the dashboard shell, owned by their features.
import '../../../chat/presentation/views/chat_tab.dart';
import '../../../missions/presentation/views/missions_tab.dart';
import '../bloc/home_bloc.dart';
import 'tabs/profile_tab.dart';
import 'tabs/score_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;
  DateTime? _lastBackPress;

  void _onTabTap(int index) {
    setState(() => _currentTab = index);
    if (index == 0) {
      final state = context.read<HomeBloc>().state;
      if (state is HomeLoaded) {
        AnalyticsService.instance.scoreViewed(
          vaultScore: state.score.score.round(),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (_currentTab != 0) {
          setState(() => _currentTab = 0);
          return;
        }
        final now = DateTime.now();
        if (_lastBackPress != null &&
            now.difference(_lastBackPress!) < const Duration(seconds: 2)) {
          SystemNavigator.pop();
        } else {
          _lastBackPress = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Press back again to exit'),
              duration: Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentTab,
        children: const [
          ScoreTab(),
          MissionsTab(),
          ChatTab(),
          ProfileTab(),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        current: _currentTab,
        onTap: _onTabTap,
      ),
    ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.current, required this.onTap});
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: BottomNavigationBar(
        currentIndex: current,
        onTap: onTap,
        backgroundColor: Colors.transparent,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.gold,
        unselectedItemColor: AppColors.textMuted,
        selectedLabelStyle: AppTextStyles.bodyS.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
        unselectedLabelStyle: AppTextStyles.bodyS.copyWith(fontSize: 11),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart_rounded),
            label: 'Score',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.flag_rounded),
            label: 'Missions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_rounded),
            label: 'CFO',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

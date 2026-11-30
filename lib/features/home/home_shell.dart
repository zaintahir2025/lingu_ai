import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/audio/audio_service.dart';
import '../../core/theme/app_theme.dart';
import '../learn/learn_screen.dart';
import '../practice/practice_screen.dart';
import '../profile/profile_screen.dart';
import '../scenarios/scenarios_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _pages = [
    LearnScreen(),
    ScenariosScreen(),
    PracticeScreen(),
    ProfileScreen(),
  ];

  void _onSelect(int i) {
    AudioService.playTap();
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: _onSelect,
              labelType: NavigationRailLabelType.all,
              backgroundColor: AppColors.surface,
              indicatorColor: AppColors.primarySoft,
              leading: const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'LinguAI',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
              ),
              destinations: [
                NavigationRailDestination(
                  icon: SvgPicture.asset('assets/images/svgs/learn.svg', height: 24),
                  label: const Text('Learn'),
                ),
                NavigationRailDestination(
                  icon: SvgPicture.asset('assets/images/svgs/scenarios.svg', height: 24),
                  label: const Text('Scenarios'),
                ),
                NavigationRailDestination(
                  icon: SvgPicture.asset('assets/images/svgs/practice.svg', height: 24),
                  label: const Text('Practice'),
                ),
                NavigationRailDestination(
                  icon: SvgPicture.asset('assets/images/svgs/profile.svg', height: 24),
                  label: const Text('Profile'),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: _pages[_index]),
          ],
        ),
      );
    }

    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _onSelect,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primarySoft,
        destinations: [
          NavigationDestination(
            icon: SvgPicture.asset('assets/images/svgs/learn.svg', height: 24),
            label: 'Learn',
          ),
          NavigationDestination(
            icon: SvgPicture.asset('assets/images/svgs/scenarios.svg', height: 24),
            label: 'Scenarios',
          ),
          NavigationDestination(
            icon: SvgPicture.asset('assets/images/svgs/practice.svg', height: 24),
            label: 'Practice',
          ),
          NavigationDestination(
            icon: SvgPicture.asset('assets/images/svgs/profile.svg', height: 24),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

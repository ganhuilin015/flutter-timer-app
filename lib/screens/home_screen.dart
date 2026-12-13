import 'package:flutter/material.dart';
import 'package:timer/widgets/banner_ad.dart';

import 'timer_screen.dart';
import 'stopwatch_screen.dart';
import 'alarm_screen.dart';
import 'world_clock_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  late final PageController _pageController;

  final List<Widget> _screens = const [
    TimerScreen(),
    StopwatchScreen(),
    AlarmScreen(),
    WorldClockScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (_currentIndex == index) return;

    setState(() {
      _currentIndex = index;
    });

    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: _screens,
      ),

      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: _onTabTapped,

            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,

            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.timer_outlined),
                selectedIcon: Icon(Icons.timer_rounded),
                label: 'Timer',
              ),

              NavigationDestination(
                icon: Icon(Icons.av_timer_outlined),
                selectedIcon: Icon(Icons.av_timer_rounded),
                label: 'Stopwatch',
              ),

              NavigationDestination(
                icon: Icon(Icons.alarm_outlined),
                selectedIcon: Icon(Icons.alarm_rounded),
                label: 'Alarm',
              ),

              NavigationDestination(
                icon: Icon(Icons.language_outlined),
                selectedIcon: Icon(Icons.language_rounded),
                label: 'World',
              ),
            ],
          ),

          const BannerAdWidget(),
        ],
      ),
    );
  }
}

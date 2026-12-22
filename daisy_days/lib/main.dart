
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_theme.dart';
import 'providers/app_state.dart';
import 'screens/habits_screen.dart';
import 'screens/home_screen.dart';
import 'screens/mood_journal_screen.dart';
import 'services/reminder_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await ReminderService.initialize();
  } catch (_) {
    // The app should still launch if notifications fail to initialize.
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState()..loadData(),
      child: const DaisyDaysApp(),
    ),
  );
}

class DaisyDaysApp extends StatelessWidget {
  const DaisyDaysApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daisy Days',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const DaisyDaysNavigation(),
    );
  }
}

class DaisyDaysNavigation extends StatefulWidget {
  const DaisyDaysNavigation({super.key});

  @override
  State<DaisyDaysNavigation> createState() =>
      _DaisyDaysNavigationState();
}

class _DaisyDaysNavigationState extends State<DaisyDaysNavigation> {
  int _selectedIndex = 0;

  static const Duration _transitionDuration =
      Duration(milliseconds: 280);

  final List<Widget> _screens = const [
    HomeScreen(),
    HabitsScreen(),
    MoodJournalScreen(),
  ];

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;

    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: List.generate(_screens.length, (index) {
          final isSelected = index == _selectedIndex;

          return IgnorePointer(
            ignoring: !isSelected,
            child: ExcludeSemantics(
              excluding: !isSelected,
              child: AnimatedOpacity(
                opacity: isSelected ? 1.0 : 0.0,
                duration: _transitionDuration,
                curve: Curves.easeInOutCubic,
                child: AnimatedSlide(
                  offset: isSelected
                      ? Offset.zero
                      : const Offset(0.035, 0),
                  duration: _transitionDuration,
                  curve: Curves.easeOutCubic,
                  child: TickerMode(
                    enabled: isSelected,
                    child: _screens[index],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.spa_outlined),
            selectedIcon: Icon(Icons.spa_rounded),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'My Mood',
          ),
        ],
      ),
    );
  }
}

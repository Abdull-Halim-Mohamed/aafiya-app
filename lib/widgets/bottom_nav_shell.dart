import 'package:flutter/material.dart';
import '../theme/aafiya_colors.dart';
import '../screens/home/home_screen.dart';
import '../screens/home/activity_tracker_screen.dart';
import '../screens/workout/workout_tracker_screen.dart';
import '../screens/nutrition/meal_planner_screen.dart';
import '../screens/profile/profile_screen.dart';

class BottomNavShell extends StatefulWidget {
  final int initialIndex;
  const BottomNavShell({super.key, this.initialIndex = 0});

  @override
  State<BottomNavShell> createState() => _BottomNavShellState();
}

class _BottomNavShellState extends State<BottomNavShell> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AafiyaColors.isDark(context);
    final screens = [
      HomeScreen(onSwitchTab: (i) => setState(() => _index = i)),
      const WorkoutTrackerScreen(embedded: true),
      const MealPlannerScreen(embedded: true),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: GestureDetector(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ActivityTrackerScreen()),
          );
        },
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: AafiyaColors.primaryGradient,
            shape: BoxShape.circle,
            boxShadow: AafiyaColors.primaryShadow(opacity: 0.35),
          ),
          child: const Icon(Icons.directions_walk_rounded, color: Colors.white, size: 28),
        ),
      ),
      bottomNavigationBar: Container(
        height: 74,
        decoration: BoxDecoration(
          color: AafiyaColors.card(context),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.4)
                  : const Color(0xFF1D1617).withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                active: _index == 0,
                onTap: () => setState(() => _index = 0),
              ),
              _NavItem(
                icon: Icons.fitness_center_rounded,
                active: _index == 1,
                onTap: () => setState(() => _index = 1),
              ),
              const SizedBox(width: 56), // space for center FAB
              _NavItem(
                icon: Icons.restaurant_menu_rounded,
                active: _index == 2,
                onTap: () => setState(() => _index = 2),
              ),
              _NavItem(
                icon: Icons.person_rounded,
                active: _index == 3,
                onTap: () => setState(() => _index = 3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 54,
        height: 54,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            active
                ? ShaderMask(
                    shaderCallback: (bounds) =>
                        AafiyaColors.secondaryGradient.createShader(bounds),
                    child: Icon(icon, color: Colors.white, size: 26),
                  )
                : Icon(
                    icon,
                    color: AafiyaColors.textMuted(context),
                    size: 25,
                  ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: active ? 5 : 0,
              height: active ? 5 : 0,
              decoration: const BoxDecoration(
                gradient: AafiyaColors.secondaryGradient,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

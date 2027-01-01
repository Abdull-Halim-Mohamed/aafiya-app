import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';
import '../auth/login_screen.dart';
import '../home/activity_tracker_screen.dart';
import '../progress/bmi_calculator_screen.dart';
import '../progress/progress_tracker_screen.dart';
import '../sleep/sleep_tracker_screen.dart';
import 'achievements_screen.dart';
import 'favorites_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _goalLabel(AppLocalizations l, String? goal) {
    switch (goal) {
      case 'lean':
        return l.t('goal_lean_title');
      case 'lose':
        return l.t('goal_lose_title');
      default:
        return l.t('goal_shape_title');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.watch<AppProvider>();
    final user = app.user;
    final isDark = AafiyaColors.isDark(context);

    return Scaffold(
      appBar: AafiyaAppBar(title: l.t('profile'), showBack: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        child: Column(
          children: [
            // Header row
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    gradient: AafiyaColors.primarySoftGradient(isDark),
                    shape: BoxShape.circle,
                  ),
                  child: const IllustrationView(
                    assetPath: 'assets/illustrations/aafiya_logo.svg',
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName.isNotEmpty == true ? user!.fullName : 'Amina Hassan',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 16.5),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _goalLabel(l, user?.goal),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                SmallGradientPillButton(
                  text: l.t('edit'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BmiCalculatorScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 3 Stat Cards: Height | Weight | Age (matches reference)
            Row(
              children: [
                Expanded(
                  child: _ProfileStatCard(
                    value: '${(user?.heightCm ?? 168).toStringAsFixed(0)}${l.t('cm')}',
                    label: l.t('height'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ProfileStatCard(
                    value: '${(user?.weightKg ?? 64).toStringAsFixed(0)}${l.t('kg')}',
                    label: l.t('weight'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ProfileStatCard(
                    value: '${user?.age ?? 26}${l.t('yo')}',
                    label: l.t('age'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Account Section
            AafiyaCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.t('account'), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  _MenuRow(
                    icon: Icons.person_outline_rounded,
                    label: l.t('bmi_calculator'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BmiCalculatorScreen()),
                    ),
                  ),
                  _MenuRow(
                    icon: Icons.emoji_events_outlined,
                    label: l.t('achievements'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AchievementsScreen()),
                    ),
                  ),
                  _MenuRow(
                    icon: Icons.history_rounded,
                    label: l.t('activity_history'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ActivityTrackerScreen()),
                    ),
                  ),
                  _MenuRow(
                    icon: Icons.show_chart_rounded,
                    label: l.t('progress_tracker'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProgressTrackerScreen()),
                    ),
                  ),
                  _MenuRow(
                    icon: Icons.bedtime_outlined,
                    label: l.t('sleep_tracker'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SleepTrackerScreen()),
                    ),
                  ),
                  _MenuRow(
                    icon: Icons.favorite_border_rounded,
                    label: l.t('favorites'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Notification + Quick Toggles
            AafiyaCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.t('notification'), style: Theme.of(context).textTheme.titleMedium),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.notifications_none_rounded,
                        color: AafiyaColors.primaryStart),
                    title: Text(l.t('pop_up_notification'),
                        style: Theme.of(context).textTheme.bodyLarge),
                    value: app.popupNotifications,
                    activeThumbColor: Colors.white,
                    activeTrackColor: AafiyaColors.secondaryStart,
                    onChanged: app.setPopupNotifications,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.dark_mode_outlined,
                        color: AafiyaColors.primaryStart),
                    title: Text(l.t('dark_mode'),
                        style: Theme.of(context).textTheme.bodyLarge),
                    value: app.isDarkMode,
                    activeThumbColor: Colors.white,
                    activeTrackColor: AafiyaColors.secondaryStart,
                    onChanged: app.setDarkMode,
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.language_rounded,
                        color: AafiyaColors.primaryStart),
                    title: Text(l.t('language'),
                        style: Theme.of(context).textTheme.bodyLarge),
                    trailing: Text(
                      app.isArabic ? 'العربية' : 'English',
                      style: const TextStyle(
                        color: AafiyaColors.secondaryStart,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: () => app.setLocale(app.isArabic ? 'en' : 'ar'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Other Section
            AafiyaCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.t('other'), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  _MenuRow(
                    icon: Icons.settings_outlined,
                    label: l.t('settings'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                  _MenuRow(
                    icon: Icons.logout_rounded,
                    label: l.t('logout'),
                    onTap: () async {
                      await app.logout();
                      if (!context.mounted) return;
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (_) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  final String value;
  final String label;
  const _ProfileStatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return AafiyaCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AafiyaColors.primaryStart,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(icon, color: AafiyaColors.primaryStart, size: 22),
      title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
    );
  }
}

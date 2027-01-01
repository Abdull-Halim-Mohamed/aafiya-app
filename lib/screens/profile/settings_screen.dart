import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.watch<AppProvider>();

    return Scaffold(
      appBar: AafiyaAppBar(title: l.t('settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AafiyaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.t('language'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('English')),
                        selected: !app.isArabic,
                        selectedColor: AafiyaColors.primaryStart,
                        labelStyle: TextStyle(color: !app.isArabic ? Colors.white : null),
                        onSelected: (_) => app.setLocale('en'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('العربية')),
                        selected: app.isArabic,
                        selectedColor: AafiyaColors.primaryStart,
                        labelStyle: TextStyle(color: app.isArabic ? Colors.white : null),
                        onSelected: (_) => app.setLocale('ar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AafiyaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.t('reminders'), style: Theme.of(context).textTheme.titleMedium),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.t('water_reminder')),
                  value: app.waterReminder,
                  activeTrackColor: AafiyaColors.secondaryStart,
                  onChanged: (v) => app.setReminder('water', v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.t('workout_reminder')),
                  value: app.workoutReminder,
                  activeTrackColor: AafiyaColors.secondaryStart,
                  onChanged: (v) => app.setReminder('workout', v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.t('sleep_reminder')),
                  value: app.sleepReminder,
                  activeTrackColor: AafiyaColors.secondaryStart,
                  onChanged: (v) => app.setReminder('sleep', v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AafiyaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.t('backend_status'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(l.t('local_offline_mode'),
                    style: const TextStyle(color: AafiyaColors.primaryStart, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Text(l.t('privacy_note'), style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GradientButton(
            text: l.t('reset_sample_data'),
            outlined: true,
            onPressed: () async {
              await app.resetDemoData();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l.t('done'))),
              );
            },
          ),
        ],
      ),
    );
  }
}

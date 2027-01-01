import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.watch<AppProvider>();
    final isAr = app.isArabic;
    final items = app.achievements;

    final challenges = [
      (
        'ch_walk_7',
        isAr ? 'تحدي المشي 7 أيام' : '7-Day Mindful Walk',
        isAr ? '7,000 خطوة يومياً' : '7,000 steps daily',
      ),
      (
        'ch_water_3',
        isAr ? 'تحدي الترطيب 3 لتر' : 'Hydration Week',
        isAr ? '2.5 لتر ماء يومياً' : '2.5L water daily',
      ),
    ];

    return Scaffold(
      appBar: AafiyaAppBar(title: l.t('achievements')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.96,
              ),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final a = items[i];
                return AafiyaCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        a.badge,
                        style: TextStyle(
                          fontSize: 34,
                          color: a.unlocked ? null : Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        a.title(isAr),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        a.desc(isAr),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 11),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: a.progress,
                          minHeight: 6,
                          backgroundColor: AafiyaColors.surface(context),
                          valueColor: AlwaysStoppedAnimation(
                            a.unlocked ? AafiyaColors.success : AafiyaColors.primaryStart,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Text(l.t('challenges'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16.5)),
            const SizedBox(height: 10),
            ...challenges.map((c) {
              final joined = app.joinedChallenges.contains(c.$1);
              return AafiyaCard(
                margin: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: AafiyaColors.secondarySoftGradient(AafiyaColors.isDark(context)),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.flag_rounded, color: AafiyaColors.secondaryStart),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.$2, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)),
                          Text(c.$3, style: Theme.of(context).textTheme.labelSmall),
                        ],
                      ),
                    ),
                    SmallGradientPillButton(
                      text: joined ? l.t('joined') : l.t('join_challenge'),
                      gradient: joined
                          ? AafiyaColors.primaryGradient
                          : AafiyaColors.secondaryGradient,
                      onPressed: () => app.toggleChallenge(c.$1),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

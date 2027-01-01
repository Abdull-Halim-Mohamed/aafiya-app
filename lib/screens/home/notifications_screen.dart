import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  IconData _iconFor(String type) {
    switch (type) {
      case 'meal':
        return Icons.restaurant_rounded;
      case 'workout':
        return Icons.fitness_center_rounded;
      case 'water':
        return Icons.water_drop_rounded;
      case 'sleep':
        return Icons.bedtime_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.watch<AppProvider>();
    final items = app.notifications;

    return Scaffold(
      appBar: AafiyaAppBar(
        title: l.t('notifications'),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: app.markAllNotificationsRead,
              child: Text(
                l.t('mark_all_read'),
                style: const TextStyle(
                  color: AafiyaColors.primaryStart,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: items.isEmpty
          ? EmptyStateView(
              icon: Icons.notifications_off_outlined,
              message: l.t('no_notifications'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: items.length,
              separatorBuilder: (_, __) => Divider(color: AafiyaColors.border(context)),
              itemBuilder: (context, idx) {
                final n = items[idx];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  leading: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: n.isRead
                          ? AafiyaColors.primarySoftGradient(AafiyaColors.isDark(context))
                          : AafiyaColors.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _iconFor(n.iconType),
                      color: n.isRead ? AafiyaColors.primaryStart : Colors.white,
                      size: 22,
                    ),
                  ),
                  title: Text(
                    n.title(app.isArabic),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700,
                        ),
                  ),
                  subtitle: Text(
                    n.timeLabel,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  trailing: n.isRead
                      ? null
                      : Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: AafiyaColors.secondaryStart,
                            shape: BoxShape.circle,
                          ),
                        ),
                );
              },
            ),
    );
  }
}

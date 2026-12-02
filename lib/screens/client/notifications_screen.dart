import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';
import 'ticket_screen.dart';

/// "Alertes" tab: in-app notifications (stand-in for push notifications).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  (IconData, Tone) _style(NotifKind k) {
    switch (k) {
      case NotifKind.soon:
        return (Icons.schedule_rounded, Tone.warning);
      case NotifKind.called:
        return (Icons.campaign_outlined, Tone.success);
      case NotifKind.warning:
        return (Icons.error_outline_rounded, Tone.danger);
      case NotifKind.info:
        return (Icons.check_circle_outline_rounded, Tone.accent);
    }
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // rebuild when light/dark mode changes
    final s = AppScope.of(context);
    final list = s.notifications;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          PageHeader(
            eyebrow: s.t('activity'),
            title: s.t('notifications'),
            trailing: list.isEmpty
                ? null
                : TextButton(
                    onPressed: s.markNotificationsRead,
                    child: Text(s.t('mark_all_read'),
                        style: const TextStyle(fontSize: 12))),
          ),
          if (list.isEmpty)
            EmptyState(
              icon: Icons.notifications_none_rounded,
              title: s.t('no_notifications'),
              subtitle: s.t('no_notifications_sub'),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Eyebrow(s.t('today')),
            ),
            GroupedList(
              children: [
                for (final n in list)
                  InkWell(
                    onTap: n.ticketId == null
                        ? null
                        : () => Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) =>
                                TicketScreen(ticketId: n.ticketId!))),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(15, 16, 15, 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Builder(builder: (_) {
                            final (icon, tone) = _style(n.kind);
                            return IconBox(icon,
                                size: 38,
                                color: toneColor(tone),
                                background: toneSoft(tone));
                          }),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    if (!n.read) ...[
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                            color: AppColors.accent,
                                            shape: BoxShape.circle),
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                    Expanded(
                                      child: Text(n.title,
                                          style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700)),
                                    ),
                                    Text(formatTime(n.at),
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: AppColors.muted)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(n.body,
                                    style: TextStyle(
                                        fontSize: 12,
                                        height: 1.45,
                                        color: AppColors.muted)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

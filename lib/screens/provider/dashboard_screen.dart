import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';

/// Provider dashboard: control the line (call next, skip, pause, close,
/// add walk-in) for one counter/service. Mobile version of the design.
class DashboardScreen extends StatelessWidget {
  final String serviceId;
  final ValueChanged<String> onServiceChanged;
  const DashboardScreen(
      {super.key, required this.serviceId, required this.onServiceChanged});

  String _todayLabel(String lang) {
    final d = DateTime.now();
    const fr = ['LUNDI', 'MARDI', 'MERCREDI', 'JEUDI', 'VENDREDI', 'SAMEDI', 'DIMANCHE'];
    const ar = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
    const en = ['MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY'];
    final names = lang == 'ar' ? ar : (lang == 'en' ? en : fr);
    return '${names[d.weekday - 1]} ${formatDate(d)}';
  }

  Future<void> _addWalkIn(BuildContext context, AppState s) async {
    final name = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('add_walkin')),
        content: TextField(
          controller: name,
          autofocus: true,
          decoration: inputDeco(s.t('walkin_name')),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(s.t('cancel'))),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(s.t('add'))),
        ],
      ),
    );
    if (ok == true) {
      String? code;
      await runAction(context, () async {
        code = await s.addWalkIn(s.managedEstId, serviceId, name.text);
      });
      if (code != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('${s.t('walkin_added')} $code'),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // rebuild when light/dark mode changes
    final s = AppScope.of(context);
    final est = s.est(s.managedEstId);
    final service = est.service(serviceId);
    final q = s.queue(est.id, serviceId);
    final cur = q.current;
    final waitingList =
        q.entries.where((e) => e.status == EntryStatus.waiting).toList();
    final prio = waitingList.where((e) => e.isPriority).toList();
    final next = prio.isNotEmpty
        ? prio.first
        : (waitingList.isNotEmpty ? waitingList.first : null);
    final avgWait = s.estimateWait(q, service);
    final rate = (60 / service.avgMinutes).toStringAsFixed(1);
    String code(int n) => s.codeFor(est.id, serviceId, n);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Eyebrow(_todayLabel(s.lang)),
                    const SizedBox(height: 5),
                    Text('${s.t('hello')}, ${s.firstName}',
                        style: const TextStyle(
                            fontSize: 24,
                            letterSpacing: -0.8,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: () => _addWalkIn(context, s),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: Text(s.t('add_short')),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Establishment badge
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              children: [
                IconBox(categoryIcon(est.category), size: 37),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(est.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700)),
                      Text('${s.t('manager_of')} · ${est.commune}',
                          style: TextStyle(
                              fontSize: 11, color: AppColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Counter / service selector
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final sv in est.services)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 7),
                    child: ChoiceChip(
                      label: Text(
                          '${sv.prefix} · ${loc(sv.label, s.lang)} (${s.queue(est.id, sv.id).waitingCount})'),
                      selected: sv.id == serviceId,
                      showCheckmark: false,
                      selectedColor: AppColors.accentSoft,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                          color: sv.id == serviceId
                              ? Colors.transparent
                              : AppColors.line),
                      labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: sv.id == serviceId
                              ? AppColors.accent
                              : AppColors.muted),
                      onSelected: (_) => onServiceChanged(sv.id),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Metrics 2x2
          Row(children: [
            Expanded(
                child: MetricCard(
                    icon: Icons.confirmation_number_outlined,
                    tone: Tone.accent,
                    label: s.t('in_queue'),
                    value: '${q.waitingCount}',
                    caption: s.t('persons'))),
            const SizedBox(width: 10),
            Expanded(
                child: MetricCard(
                    icon: Icons.schedule_rounded,
                    tone: Tone.warning,
                    label: s.t('avg_wait'),
                    value: '$avgWait',
                    caption: s.t('minutes'))),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
                child: MetricCard(
                    icon: Icons.check_circle_outline_rounded,
                    tone: Tone.success,
                    label: s.t('served_today'),
                    value: '${q.servedToday}',
                    caption: '${q.skippedToday} ${s.t('skipped_today')}')),
            const SizedBox(width: 10),
            Expanded(
                child: MetricCard(
                    icon: Icons.speed_rounded,
                    tone: Tone.neutral,
                    label: s.t('pace'),
                    value: '$rate/h',
                    caption: s.t('pace_normal'))),
          ]),
          const SizedBox(height: 14),
          // Now serving panel
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Eyebrow('${s.t('counter')} ${service.prefix}'),
                          const SizedBox(height: 4),
                          Text(s.t('current_ticket'),
                              style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                    q.status == QueueStatus.open
                        ? StatusPill(s.t('line_active'))
                        : QueueStatusPill(q.status),
                  ],
                ),
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(vertical: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Column(
                    children: [
                      Eyebrow(s.t('now'), color: const Color(0x8CFFFFFF)),
                      const SizedBox(height: 4),
                      Text(cur == null ? '—' : code(cur.number),
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 44,
                              letterSpacing: -2,
                              fontWeight: FontWeight.w800)),
                      Text(loc(service.label, s.lang),
                          style: const TextStyle(
                              color: Color(0xA6FFFFFF), fontSize: 12)),
                    ],
                  ),
                ),
                if (cur != null)
                  _PersonRow(entry: cur)
                else
                  Text(s.t('nobody_called'),
                      style: TextStyle(color: AppColors.muted)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: SizedBox(
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: q.status == QueueStatus.open &&
                                  (cur != null || next != null)
                              ? () => runAction(context, () => s.callNext(est.id, serviceId))
                              : null,
                          icon: const Icon(Icons.check_rounded, size: 18),
                          label: Text(
                              cur != null ? s.t('mark_served') : s.t('call_next'),
                              overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: cur != null && q.status == QueueStatus.open
                              ? () => runAction(
                                  context,
                                  () => s.callNext(est.id, serviceId,
                                      skipCurrent: true))
                              : null,
                          icon: const Icon(Icons.skip_next_rounded, size: 18),
                          label: Text(s.t('skip')),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                            foregroundColor: AppColors.muted),
                        onPressed: q.status == QueueStatus.closed
                            ? null
                            : () => runAction(
                                context,
                                () => s.setQueueStatus(
                                    est.id,
                                    serviceId,
                                    q.status == QueueStatus.paused
                                        ? QueueStatus.open
                                        : QueueStatus.paused)),
                        icon: Icon(
                            q.status == QueueStatus.paused
                                ? Icons.play_arrow_rounded
                                : Icons.pause_rounded,
                            size: 18),
                        label: Text(q.status == QueueStatus.paused
                            ? s.t('resume')
                            : s.t('pause')),
                      ),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                            foregroundColor: q.status == QueueStatus.closed
                                ? AppColors.success
                                : AppColors.danger),
                        onPressed: () => runAction(
                            context,
                            () => s.setQueueStatus(
                                est.id,
                                serviceId,
                                q.status == QueueStatus.closed
                                    ? QueueStatus.open
                                    : QueueStatus.closed)),
                        icon: Icon(
                            q.status == QueueStatus.closed
                                ? Icons.lock_open_rounded
                                : Icons.lock_outline_rounded,
                            size: 18),
                        label: Text(q.status == QueueStatus.closed
                            ? s.t('open_queue')
                            : s.t('close_queue')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Next client panel
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Eyebrow(s.t('next_client')),
                          const SizedBox(height: 4),
                          Text(next == null ? s.t('line_done') : code(next.number),
                              style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                    if (next != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.schedule_rounded,
                              size: 16, color: AppColors.warning),
                          const SizedBox(width: 4),
                          Text('~${service.avgMinutes} ${s.t('min')}',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.warning)),
                        ],
                      ),
                  ],
                ),
                if (next == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.check_circle_outline_rounded,
                              size: 32, color: AppColors.success),
                          const SizedBox(height: 10),
                          Text(s.t('everyone_served'),
                              style: TextStyle(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  )
                else ...[
                  const SizedBox(height: 18),
                  _PersonRow(entry: next),
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 16),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.symmetric(
                          horizontal: BorderSide(color: AppColors.line)),
                    ),
                    child: Row(
                      children: [
                        _meta(s.t('arrival'),
                            next.checkedIn ? s.t('arrived') : s.t('on_the_way')),
                        _meta(s.t('priority_short'),
                            next.isPriority ? s.t('yes') : s.t('normal')),
                        _meta(s.t('channel'),
                            next.isWalkIn ? s.t('walkin') : s.t('online')),
                      ],
                    ),
                  ),
                  PrimaryButton(
                    label: '${s.t('call')} ${code(next.number)}',
                    icon: Icons.campaign_outlined,
                    color: AppColors.accent,
                    onPressed: q.status == QueueStatus.open
                        ? () => runAction(
                            context, () => s.callNext(est.id, serviceId))
                        : null,
                  ),
                ],
              ],
            ),
          ),
          // Queue list
          SectionHeading(
            title: s.t('waiting_line'),
            action: Text(s.t('realtime'),
                style: TextStyle(fontSize: 11, color: AppColors.muted)),
          ),
          if (waitingList.isEmpty)
            Text(s.t('nobody'), style: TextStyle(color: AppColors.muted))
          else
            GroupedList(
              children: [
                for (var i = 0; i < waitingList.length; i++)
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 56,
                          child: Text(code(waitingList[i].number),
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w800)),
                        ),
                        Expanded(
                          child: Text(waitingList[i].clientName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13)),
                        ),
                        if (waitingList[i].isPriority)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 6),
                            child: StatusPill(s.t('priority_short'),
                                tone: Tone.danger),
                          ),
                        StatusPill(
                          waitingList[i].isWalkIn
                              ? s.t('walkin')
                              : (waitingList[i].checkedIn
                                  ? s.t('arrived')
                                  : s.t('online')),
                          tone: waitingList[i].isWalkIn
                              ? Tone.neutral
                              : (waitingList[i].checkedIn
                                  ? Tone.success
                                  : Tone.accent),
                        ),
                        const SizedBox(width: 8),
                        Text('~${(i + 1) * service.avgMinutes}′',
                            style: TextStyle(
                                fontSize: 11, color: AppColors.muted)),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _meta(String label, String value) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(fontSize: 10, color: AppColors.muted)),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

class _PersonRow extends StatelessWidget {
  final QueueEntry entry;
  const _PersonRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // rebuild when light/dark mode changes
    final s = AppScope.of(context);
    return Row(
      children: [
        InitialsAvatar(entry.clientName, size: 46),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(entry.clientName,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(
                  '${entry.isWalkIn ? s.t('walkin') : s.t('online')}'
                  '${entry.isPriority ? ' · ${s.t('priority_short')}' : ''}'
                  ' · ${entry.checkedIn ? s.t('arrived') : s.t('on_the_way')}',
                  style:
                      TextStyle(fontSize: 11, color: AppColors.muted)),
            ],
          ),
        ),
      ],
    );
  }
}

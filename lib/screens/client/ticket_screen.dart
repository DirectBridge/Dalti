import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';

/// Live queue tracker for one ticket ("File en direct" in the design).
class TicketScreen extends StatefulWidget {
  final String ticketId;
  final bool justBooked;
  const TicketScreen({super.key, required this.ticketId, this.justBooked = false});

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.justBooked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final s = AppScope.read(context);
        if (!s.hasTicket(widget.ticketId)) return;
        final tk = s.ticket(widget.ticketId);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.success,
          content: Text(tk.appointmentAt != null
              ? s.t('appointment_booked')
              : '${s.t('ticket_booked')} ${tk.code}'),
        ));
      });
    }
  }

  Future<void> _cancel(AppState s, Ticket tk) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('cancel_ticket')),
        content: Text(s.t('cancel_confirm')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(s.t('no'))),
          TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(s.t('yes'))),
        ],
      ),
    );
    if (ok == true && mounted) {
      await runAction(context, () async {
        await s.cancelTicket(tk);
        if (mounted) Navigator.of(context).pop();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // rebuild when light/dark mode changes
    final s = AppScope.of(context);
    // The ticket may disappear (e.g. after signing out or switching to the
    // online data): leave the screen gracefully.
    if (!s.hasTicket(widget.ticketId)) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: BackSquareButton()),
              ),
              Expanded(
                child: EmptyState(
                    icon: Icons.confirmation_number_outlined,
                    title: s.t('no_active')),
              ),
            ],
          ),
        ),
      );
    }
    final tk = s.ticket(widget.ticketId);
    final e = s.est(tk.estId);
    final service = e.service(tk.serviceId);
    final q = s.queue(tk.estId, tk.serviceId);
    final ahead = s.peopleAhead(tk);
    final wait = s.ticketWaitMinutes(tk);
    final progress = s.ticketProgress(tk);
    final isLive =
        tk.status == TicketStatus.waiting || tk.status == TicketStatus.called;

    // Status pill + message depending on state.
    late final Tone tone;
    late final String pill;
    late final String message;
    late final String sub;
    switch (tk.status) {
      case TicketStatus.waiting:
        final soon = ahead <= s.alertThreshold;
        tone = Tone.warning;
        pill = s.t('pill_waiting');
        message = ahead == 0
            ? s.t('you_are_next')
            : s.t('n_before_you').replaceAll('{n}', '$ahead');
        sub = soon ? s.t('status_soon') : s.t('stay_close');
      case TicketStatus.called:
        tone = Tone.success;
        pill = s.t('pill_called');
        message = s.t('status_called');
        sub = s.t('missed_rule');
      case TicketStatus.served:
        tone = Tone.success;
        pill = s.t('status_served');
        message = s.t('status_served');
        sub = formatDate(tk.createdAt);
      case TicketStatus.skipped:
        tone = Tone.danger;
        pill = s.t('status_skipped');
        message = s.t('status_skipped');
        sub = s.t('missed_rule');
      case TicketStatus.cancelled:
        tone = Tone.neutral;
        pill = s.t('status_cancelled');
        message = s.t('status_cancelled');
        sub = formatDate(tk.createdAt);
      case TicketStatus.scheduled:
        tone = Tone.accent;
        pill = s.t('status_scheduled');
        message =
            '${formatDate(tk.appointmentAt!)} · ${formatTime(tk.appointmentAt!)}';
        sub = s.t('appointment_note');
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Row(
              children: [
                const BackSquareButton(),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(isLive ? s.t('live_line') : s.t('ticket_title')),
                      const SizedBox(height: 4),
                      Text(e.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 19, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
                if (isLive) const _LiveDot(),
              ],
            ),
            // Hero
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 22),
              child: Column(
                children: [
                  Eyebrow(s.t('your_ticket')),
                  const SizedBox(height: 7),
                  Text(tk.code,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                          fontSize: 54,
                          height: 1,
                          letterSpacing: -3,
                          fontWeight: FontWeight.w800,
                          color: AppColors.text)),
                  const SizedBox(height: 10),
                  StatusPill(pill, tone: tone),
                  const SizedBox(height: 18),
                  Text(message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 5),
                  Text(sub,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 12, color: AppColors.muted)),
                  const SizedBox(height: 4),
                  Text(loc(service.label, s.lang),
                      style: TextStyle(
                          fontSize: 12, color: AppColors.accent)),
                ],
              ),
            ),
            if (isLive) ...[
              // 3 stats
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    _queueStat(s.t('in_progress'),
                        q.nowServing == 0 ? '—' : s.codeFor(tk.estId, tk.serviceId, q.nowServing),
                        s.t('now'), false),
                    _queueStat(s.t('your_position'),
                        '${ahead + 1}', s.t('in_line'), true,
                        sup: s.t('ordinal_suffix')),
                    _queueStat(s.t('est_time'), '~$wait', s.t('minutes'), false),
                  ],
                ),
              ),
              // Progress
              Container(
                margin: const EdgeInsets.only(top: 16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.line),
                ),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Eyebrow(s.t('progress')),
                              const SizedBox(height: 4),
                              Text(s.t('your_wait'),
                                  style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                        Text('${(progress * 100).round()}%',
                            style: TextStyle(
                                color: AppColors.accent,
                                fontSize: 14,
                                fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ProgressBar(value: progress, height: 8),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _timeLabel(s.t('ticket_taken'), formatTime(tk.createdAt),
                            CrossAxisAlignment.start),
                        const Spacer(),
                        _timeLabel(s.t('expected_time'),
                            formatTime(DateTime.now().add(Duration(minutes: wait))),
                            CrossAxisAlignment.end),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            if (tk.isActive) ...[
              // QR check-in
              Container(
                margin: const EdgeInsets.only(top: 16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: QrImageView(
                        data: tk.qrPayload,
                        version: QrVersions.auto,
                        size: 104,
                        backgroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Eyebrow(s.t('checkin')),
                          const SizedBox(height: 6),
                          Text(s.t('show_qr'),
                              style: const TextStyle(
                                  fontSize: 13, height: 1.45)),
                          const SizedBox(height: 10),
                          tk.checkedIn
                              ? StatusPill(s.t('checked_in'))
                              : StatusPill(s.t('not_checked_in'),
                                  tone: Tone.neutral),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (isLive) ...[
              const SizedBox(height: 14),
              InfoNote(s
                  .t('notif_enabled')
                  .replaceAll('{n}', '${s.alertThreshold}')),
            ],
            if (tk.isActive) ...[
              const SizedBox(height: 18),
              SecondaryButton(
                label: s.t('cancel_ticket'),
                icon: Icons.close_rounded,
                foreground: AppColors.danger,
                onPressed: () => _cancel(s, tk),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _queueStat(String label, String value, String small, bool highlight,
      {String? sup}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: highlight
            ? BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: shadowSm,
              )
            : null,
        child: Column(
          children: [
            Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: AppColors.muted)),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(
                      text: value,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800)),
                  if (sup != null)
                    TextSpan(
                        text: sup,
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w700)),
                ]),
                textDirection: TextDirection.ltr,
              ),
            ),
            const SizedBox(height: 3),
            Text(small,
                style: TextStyle(fontSize: 10, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }

  Widget _timeLabel(String label, String value, CrossAxisAlignment align) =>
      Column(
        crossAxisAlignment: align,
        children: [
          Text(label,
              style: TextStyle(fontSize: 10, color: AppColors.muted)),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w800)),
        ],
      );
}

class _LiveDot extends StatelessWidget {
  const _LiveDot();

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // rebuild when light/dark mode changes
    final s = AppScope.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.success,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.successSoft, width: 2),
          ),
        ),
        const SizedBox(width: 5),
        Text(s.t('live'),
            style: TextStyle(
                color: AppColors.success,
                fontSize: 10,
                fontWeight: FontWeight.w800)),
      ],
    );
  }
}

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../data/models.dart';
import '../data/remote.dart';
import 'prefs.dart';
import 'strings.dart';

/// Single source of truth of the app.
///
/// * **Online** (default): data comes from the Supabase project "Dalti".
///   Reads are refreshed live through Supabase Realtime; every action calls a
///   SQL function (RPC) on the server, then reloads.
/// * **Offline fallback**: if Supabase can't be reached (or in tests), the app
///   keeps working on the built-in dummy data with the same logic, locally.
///
/// Client preferences (theme, language, alerts, demo mode) and the session are
/// stored locally on the phone through [LocalPrefs], never in the database.
class AppState extends ChangeNotifier {
  AppState({this.prefs, this.remote}) {
    _loadPrefs();
    establishments = buildEstablishments();
    for (final q in buildQueues(establishments)) {
      _queues[q.key] = q;
    }
    _seedHistory();
    _startSimulation();
  }

  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  final LocalPrefs? prefs;
  final DaltiRemote? remote;

  final _rng = Random(7);
  Timer? _timer;
  Timer? _debounce;
  int _ticketSeq = 1000;

  // ---------------- Connection ----------------
  bool online = false; // true once Supabase data is loaded
  bool connecting = false;
  bool get _useRemote => remote != null && online;

  // ---------------- Session ----------------
  String lang = 'fr';
  bool loggedIn = false;
  String userName = '';
  String phone = '';
  String? profileId; // Supabase profile id (null offline)
  UserRole? role;
  String managedEstId = 'e1';

  // ---------------- Local preferences ----------------
  ThemeMode themeMode = ThemeMode.system;
  int alertThreshold = 3;
  bool smsFallback = true;
  bool demoMode = true;

  // ---------------- Data ----------------
  List<Establishment> establishments = [];
  final Map<String, QueueState> _queues = {};
  final List<Ticket> tickets = [];
  final List<AppNotification> notifications = [];
  final Set<String> _alertedIds = {}; // tickets already alerted "soon"

  String t(String key) => S.get(lang, key);
  String get displayName => userName.isEmpty ? 'Client Dalti' : userName;
  String get firstName => displayName.split(' ').first;
  bool get isRtl => lang == 'ar';

  // ================= Preferences & session =================

  void _loadPrefs() {
    final p = prefs;
    if (p == null) return;
    themeMode = p.themeMode;
    lang = p.language;
    alertThreshold = p.alertThreshold;
    smsFallback = p.smsFallback;
    demoMode = p.demoMode;
    if (p.phone != null) {
      loggedIn = true;
      phone = p.phone!;
      userName = p.fullName ?? '';
      profileId = p.profileId;
      managedEstId = p.managedEstablishment ?? 'e1';
      role = switch (p.role) {
        'client' => UserRole.client,
        'provider' => UserRole.provider,
        _ => null,
      };
    }
  }

  void setThemeMode(ThemeMode m) {
    themeMode = m;
    prefs?.setThemeMode(m);
    notifyListeners();
  }

  void setLang(String l) {
    lang = l;
    prefs?.setLanguage(l);
    notifyListeners();
  }

  void setAlertThreshold(int v) {
    alertThreshold = v;
    prefs?.setAlertThreshold(v);
    notifyListeners();
  }

  void setSmsFallback(bool v) {
    smsFallback = v;
    prefs?.setSmsFallback(v);
    notifyListeners();
  }

  void setDemoMode(bool v) {
    demoMode = v;
    prefs?.setDemoMode(v);
    notifyListeners();
  }

  /// Signs in (or signs up) with the phone number. Online, this creates or
  /// finds the profile in Supabase.
  Future<void> login(String name, String phoneNumber) async {
    if (name.trim().isNotEmpty) userName = name.trim();
    phone = phoneNumber;
    loggedIn = true;
    notifyListeners();
    if (remote != null && online) {
      try {
        final p = await remote!.upsertProfile(phone, userName);
        profileId = p.id;
        userName = p.fullName;
        await _reload();
      } on RemoteError {
        // stays usable offline
      }
    }
    await prefs?.saveSession(profileId: profileId, fullName: userName, phone: phone);
    notifyListeners();
  }

  Future<void> chooseRole(UserRole r, {String? estId}) async {
    role = r;
    if (estId != null) managedEstId = estId;
    notifyListeners();
    await prefs?.saveRole(r.name, managedEstablishment: estId);
    if (_useRemote && profileId != null) {
      try {
        await remote!.setRole(profileId!, r.name, establishmentId: estId);
      } on RemoteError {
        // role is kept locally anyway
      }
    }
  }

  void switchRole() {
    role = null;
    prefs?.saveRole(null);
    notifyListeners();
  }

  Future<void> logout() async {
    loggedIn = false;
    role = null;
    profileId = null;
    userName = '';
    phone = '';
    notifications.clear();
    await prefs?.clearSession();
    if (_useRemote) {
      tickets.clear();
      try {
        await _reload();
      } on RemoteError {
        // ignore
      }
    }
    notifyListeners();
  }

  // ================= Supabase connection =================

  /// Loads the data from Supabase and starts listening to live changes.
  /// Falls back silently to the dummy data if the server can't be reached.
  Future<void> connect() async {
    if (remote == null || connecting) return;
    connecting = true;
    notifyListeners();
    try {
      if (loggedIn && profileId == null) {
        final p = await remote!.upsertProfile(phone, userName);
        profileId = p.id;
        userName = p.fullName;
        await prefs?.saveSession(profileId: profileId, fullName: userName, phone: phone);
      }
      await _reload();
      online = true;
      remote!.subscribe(_scheduleRefresh);
    } on RemoteError {
      online = false;
    } finally {
      connecting = false;
      notifyListeners();
    }
  }

  /// Debounced refresh triggered by Supabase Realtime events.
  void _scheduleRefresh() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        await _reload();
        online = true;
      } on RemoteError {
        // keep the last data on screen
      }
      notifyListeners();
    });
  }

  Future<void> _reload() async {
    final snap = await remote!.load(profileId: profileId);
    final previous = {for (final tk in tickets) tk.id: tk.status};
    establishments = snap.establishments;
    _queues
      ..clear()
      ..addEntries(snap.queues.map((q) => MapEntry(q.key, q)));
    tickets
      ..clear()
      ..addAll(snap.myTickets);
    for (final tk in tickets) {
      tk.alertedSoon = _alertedIds.contains(tk.id);
    }
    _notifyStatusChanges(previous);
    _checkAlerts();
  }

  /// Turns server-side status changes of the user's tickets into alerts.
  void _notifyStatusChanges(Map<String, TicketStatus> previous) {
    for (final tk in tickets) {
      final before = previous[tk.id];
      if (before == null || before == tk.status) continue;
      final place = est(tk.estId).name;
      switch (tk.status) {
        case TicketStatus.called:
          _notify(
            kind: NotifKind.called,
            t('alert_called_title'),
            t('alert_called_body').replaceAll('{code}', tk.code),
            ticketId: tk.id,
            urgent: true,
          );
        case TicketStatus.served:
          _notify(
            kind: NotifKind.info,
            t('status_served'),
            t('alert_served_body').replaceAll('{place}', place),
            ticketId: tk.id,
          );
        case TicketStatus.skipped:
          _notify(
            kind: NotifKind.warning,
            t('status_skipped'),
            t('alert_skipped_body').replaceAll('{code}', tk.code),
            ticketId: tk.id,
          );
        default:
          break;
      }
    }
  }

  /// Runs a server call and converts its error code into a translated message.
  Future<T> _server<T>(Future<T> Function(DaltiRemote r) call) async {
    try {
      final result = await call(remote!);
      await _reload();
      notifyListeners();
      return result;
    } on RemoteError catch (e) {
      throw t(switch (e.code) {
        'QUEUE_CLOSED' => 'err_closed',
        'QUEUE_PAUSED' => 'err_paused',
        'DUPLICATE_TICKET' => 'err_duplicate',
        'SLOT_IN_PAST' => 'err_slot',
        _ => 'err_network',
      });
    }
  }

  Future<String> _ensureProfile() async {
    profileId ??= (await remote!.upsertProfile(phone, userName)).id;
    await prefs?.saveSession(profileId: profileId, fullName: userName, phone: phone);
    return profileId!;
  }

  String _serviceUuid(String estId, String serviceId) =>
      est(estId).service(serviceId).remoteId!;

  // ================= Queries =================

  Establishment est(String id) => establishments.firstWhere((e) => e.id == id);

  QueueState queue(String estId, String serviceId) =>
      _queues['$estId|$serviceId']!;

  List<QueueState> queuesOf(String estId) =>
      _queues.values.where((q) => q.estId == estId).toList();

  int totalWaiting(String estId) =>
      queuesOf(estId).fold(0, (sum, q) => sum + q.waitingCount);

  /// Overall status of an establishment (open if at least one line is open).
  QueueStatus estStatus(String estId) {
    final qs = queuesOf(estId);
    if (qs.any((q) => q.status == QueueStatus.open)) return QueueStatus.open;
    if (qs.any((q) => q.status == QueueStatus.paused)) return QueueStatus.paused;
    return QueueStatus.closed;
  }

  /// Shortest estimated wait (minutes) among the establishment's services.
  int bestWaitMinutes(String estId) {
    final e = est(estId);
    var best = 1 << 30;
    for (final s in e.services) {
      final w = estimateWait(queue(estId, s.id), s);
      if (w < best) best = w;
    }
    return best == 1 << 30 ? 0 : best;
  }

  int estimateWait(QueueState q, ServiceType s) {
    final current = q.current != null ? 1 : 0;
    return (q.waitingCount * s.avgMinutes) + (current * s.avgMinutes ~/ 2);
  }

  List<Ticket> get activeTickets =>
      tickets.where((t) => t.isActive && t.appointmentAt == null).toList();

  List<Ticket> get appointments =>
      tickets.where((t) => t.status == TicketStatus.scheduled).toList();

  List<Ticket> get history =>
      tickets.where((t) => !t.isActive).toList().reversed.toList();

  Ticket ticket(String id) => tickets.firstWhere((t) => t.id == id);

  bool hasTicket(String id) => tickets.any((t) => t.id == id);

  /// People still in front of this ticket in its line.
  int peopleAhead(Ticket tk) {
    if (tk.status != TicketStatus.waiting) return 0;
    final q = _queues['${tk.estId}|${tk.serviceId}'];
    if (q == null) return 0;
    return q.entries
        .where((e) =>
            e.status == EntryStatus.waiting &&
            e.ticketId != tk.id &&
            (e.number < tk.number || (e.isPriority && !tk.isPriority)))
        .length;
  }

  int ticketWaitMinutes(Ticket tk) {
    final s = est(tk.estId).service(tk.serviceId);
    final q = _queues['${tk.estId}|${tk.serviceId}'];
    final current = q?.current != null ? s.avgMinutes ~/ 2 : 0;
    return peopleAhead(tk) * s.avgMinutes + current;
  }

  /// 0..1 progress of a ticket from booking to being called.
  double ticketProgress(Ticket tk) {
    if (tk.status == TicketStatus.called || tk.status == TicketStatus.served) {
      return 1;
    }
    if (tk.status != TicketStatus.waiting) return 0;
    final total = tk.initialAhead + 1;
    final done = total - peopleAhead(tk);
    return (done / total).clamp(0.05, 1.0).toDouble();
  }

  int get unreadCount => notifications.where((n) => !n.read).length;

  void markNotificationsRead() {
    for (final n in notifications) {
      n.read = true;
    }
    notifyListeners();
  }

  String _code(ServiceType s, int number) =>
      '${s.prefix}-${number.toString().padLeft(3, '0')}';

  String codeFor(String estId, String serviceId, int number) =>
      _code(est(estId).service(serviceId), number);

  // ================= Client actions =================

  /// Books a ticket now. Throws a translated error message (String).
  Future<Ticket> bookTicket(String estId, String serviceId,
      {bool priority = false}) async {
    if (_useRemote) {
      final id = await _server((r) async => r.bookTicket(
          await _ensureProfile(), _serviceUuid(estId, serviceId), priority));
      return ticket(id);
    }
    return _localBook(estId, serviceId, priority);
  }

  Future<Ticket> bookAppointment(
      String estId, String serviceId, DateTime at) async {
    if (_useRemote) {
      final id = await _server((r) async => r.bookAppointment(
          await _ensureProfile(), _serviceUuid(estId, serviceId), at));
      return ticket(id);
    }
    return _localAppointment(estId, serviceId, at);
  }

  Future<void> cancelTicket(Ticket tk) async {
    if (_useRemote) {
      await _server((r) async => r.cancelTicket(tk.id, await _ensureProfile()));
      return;
    }
    final q = _queues['${tk.estId}|${tk.serviceId}'];
    q?.entries.removeWhere((e) => e.ticketId == tk.id);
    tk.status = TicketStatus.cancelled;
    notifyListeners();
  }

  Future<void> rateTicket(Ticket tk, int stars, String comment) async {
    if (_useRemote) {
      await _server((r) async =>
          r.rateTicket(tk.id, await _ensureProfile(), stars, comment));
      return;
    }
    tk.rating = stars;
    est(tk.estId).reviews.insert(
          0,
          Review(displayName, stars,
              comment.trim().isEmpty ? '—' : comment.trim(), DateTime.now()),
        );
    notifyListeners();
  }

  // ================= Provider actions =================

  /// Serves the current client (or skips them) and calls the next one.
  /// Priority clients are called first.
  Future<void> callNext(String estId, String serviceId,
      {bool skipCurrent = false}) async {
    if (_useRemote) {
      await _server((r) =>
          r.callNext(_serviceUuid(estId, serviceId), skipCurrent: skipCurrent));
      return;
    }
    _localCallNext(estId, serviceId, skipCurrent: skipCurrent);
  }

  Future<void> setQueueStatus(
      String estId, String serviceId, QueueStatus status) async {
    if (_useRemote) {
      await _server((r) => r.setQueueStatus(_serviceUuid(estId, serviceId), status));
      return;
    }
    queue(estId, serviceId).status = status;
    notifyListeners();
  }

  /// Adds a walk-in client (person without the app) and returns its code.
  Future<String> addWalkIn(String estId, String serviceId, String name) async {
    if (_useRemote) {
      return _server((r) => r.addWalkIn(_serviceUuid(estId, serviceId), name));
    }
    final q = queue(estId, serviceId);
    q.lastIssued++;
    q.entries.add(QueueEntry(
      number: q.lastIssued,
      clientName:
          name.trim().isEmpty ? '${t('walkin')} #${q.lastIssued}' : name.trim(),
      isWalkIn: true,
      checkedIn: true,
    ));
    notifyListeners();
    return _code(est(estId).service(serviceId), q.lastIssued);
  }

  /// Verifies a ticket code (or QR payload) at the venue.
  /// Returns 'valid', 'already' or 'invalid'.
  Future<String> checkIn(String estId, String input) async {
    if (_useRemote) {
      return _server((r) => r.checkIn(estId, input));
    }
    var code = input.trim().toUpperCase();
    if (code.startsWith('DALTI|')) {
      final parts = code.split('|');
      if (parts.length == 4) code = parts[3];
    }
    for (final q in queuesOf(estId)) {
      final s = est(estId).service(q.serviceId);
      for (final e in q.entries) {
        if (_code(s, e.number) == code) {
          if (e.checkedIn) return 'already';
          e.checkedIn = true;
          if (e.ticketId != null && hasTicket(e.ticketId!)) {
            ticket(e.ticketId!).checkedIn = true;
          }
          notifyListeners();
          return 'valid';
        }
      }
    }
    return 'invalid';
  }

  // ================= Local (offline) implementations =================

  Ticket _localBook(String estId, String serviceId, bool priority) {
    final q = queue(estId, serviceId);
    if (q.status == QueueStatus.closed) throw t('err_closed');
    if (q.status == QueueStatus.paused) throw t('err_paused');
    if (tickets.any((tk) => tk.estId == estId && tk.isActive)) {
      throw t('err_duplicate');
    }
    final s = est(estId).service(serviceId);
    q.lastIssued++;
    final number = q.lastIssued;
    final tk = Ticket(
      id: 'T${_ticketSeq++}',
      estId: estId,
      serviceId: serviceId,
      number: number,
      code: _code(s, number),
      createdAt: DateTime.now(),
      isPriority: priority,
      initialAhead: q.waitingCount,
    );
    q.entries.add(QueueEntry(
      number: number,
      clientName: displayName,
      isPriority: priority,
      ticketId: tk.id,
    ));
    tickets.add(tk);
    _checkAlerts();
    notifyListeners();
    return tk;
  }

  Ticket _localAppointment(String estId, String serviceId, DateTime at) {
    if (tickets.any((tk) => tk.estId == estId && tk.isActive)) {
      throw t('err_duplicate');
    }
    final s = est(estId).service(serviceId);
    final number = 100 + _rng.nextInt(800);
    final tk = Ticket(
      id: 'T${_ticketSeq++}',
      estId: estId,
      serviceId: serviceId,
      number: number,
      code: 'RDV-${s.prefix}$number',
      createdAt: DateTime.now(),
      appointmentAt: at,
      initialAhead: 0,
      status: TicketStatus.scheduled,
    );
    tickets.add(tk);
    notifyListeners();
    return tk;
  }

  void _localCallNext(String estId, String serviceId, {bool skipCurrent = false}) {
    final q = queue(estId, serviceId);
    final previous = {for (final tk in tickets) tk.id: tk.status};
    final cur = q.current;
    if (cur != null) {
      q.entries.remove(cur);
      if (skipCurrent) {
        q.skippedToday++;
      } else {
        q.servedToday++;
      }
      if (cur.ticketId != null && hasTicket(cur.ticketId!)) {
        ticket(cur.ticketId!).status =
            skipCurrent ? TicketStatus.skipped : TicketStatus.served;
      }
    }
    if (q.status == QueueStatus.open) {
      final waiting =
          q.entries.where((e) => e.status == EntryStatus.waiting).toList();
      if (waiting.isNotEmpty) {
        final prio = waiting.where((e) => e.isPriority).toList();
        final next = prio.isNotEmpty ? prio.first : waiting.first;
        next.status = EntryStatus.called;
        q.nowServing = next.number;
        if (next.ticketId != null && hasTicket(next.ticketId!)) {
          ticket(next.ticketId!).status = TicketStatus.called;
        }
      }
    }
    _notifyStatusChanges(previous);
    _checkAlerts();
    notifyListeners();
  }

  // ================= Alerts =================

  void _checkAlerts() {
    for (final tk in tickets) {
      if (tk.status != TicketStatus.waiting || tk.alertedSoon) continue;
      final ahead = peopleAhead(tk);
      if (ahead <= alertThreshold) {
        tk.alertedSoon = true;
        _alertedIds.add(tk.id);
        _notify(
          kind: NotifKind.soon,
          t('alert_soon_title'),
          t('alert_soon_body')
              .replaceAll('{n}', '$ahead')
              .replaceAll('{place}', est(tk.estId).name),
          ticketId: tk.id,
          urgent: true,
        );
      }
    }
  }

  void _notify(String title, String body,
      {String? ticketId, bool urgent = false, NotifKind kind = NotifKind.info}) {
    notifications.insert(
      0,
      AppNotification(
          kind: kind, title: title, body: body, at: DateTime.now(), ticketId: ticketId),
    );
    // In-app banner (stands in for a push notification in the MVP).
    if (role == UserRole.client) {
      final suffix = (urgent && smsFallback) ? '  ·  ${t('sms_sent')}' : '';
      messengerKey.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor:
              urgent ? const Color(0xFF367BF5) : const Color(0xFF142B45),
          duration: const Duration(seconds: 4),
          content: Text('🔔 $title\n$body$suffix',
              style: const TextStyle(color: Colors.white)),
        ));
    }
  }

  // ================= Demo simulation =================
  // Makes the demo feel alive: lines where the user is waiting move forward,
  // and new clients arrive at the line the provider manages.

  void _startSimulation() {
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _tick());
  }

  /// Stops the live simulation timer (used by tests).
  void stopSimulation() => _timer?.cancel();

  Future<void> _tick() async {
    if (!demoMode || !loggedIn) return;
    if (_useRemote) {
      await _remoteTick();
    } else {
      _localTick();
    }
  }

  Future<void> _remoteTick() async {
    try {
      final mine = tickets.where((tk) =>
          tk.appointmentAt == null &&
          (tk.status == TicketStatus.waiting || tk.status == TicketStatus.called));
      final touched = <String>{};
      for (final tk in mine) {
        if (!touched.add('${tk.estId}|${tk.serviceId}')) continue;
        final q = _queues['${tk.estId}|${tk.serviceId}'];
        if (q == null || q.status != QueueStatus.open) continue;
        // when it's the user's turn, give them a few seconds to see it
        final chance = tk.status == TicketStatus.called ? 0.3 : 0.55;
        if (_rng.nextDouble() < chance) {
          await remote!.callNext(_serviceUuid(tk.estId, tk.serviceId));
        }
      }
      if (role == UserRole.provider) {
        for (final q in queuesOf(managedEstId)) {
          if (q.status == QueueStatus.open &&
              q.waitingCount < 14 &&
              _rng.nextDouble() < 0.08) {
            await remote!.addWalkIn(_serviceUuid(q.estId, q.serviceId),
                randomClientName(_rng.nextInt(1000)));
          }
        }
      }
    } on RemoteError {
      // ignore: the next tick will try again
    }
  }

  void _localTick() {
    var changed = false;
    for (final q in _queues.values) {
      if (q.status != QueueStatus.open) continue;
      // The provider controls their own line manually.
      if (role == UserRole.provider && q.estId == managedEstId) continue;
      final hasMyTicket = tickets.any(
          (tk) => tk.isActive && tk.estId == q.estId && tk.serviceId == q.serviceId);
      final advanceChance = hasMyTicket ? 0.55 : 0.2;
      if (_rng.nextDouble() < advanceChance) {
        final cur = q.current;
        if (cur == null || cur.ticketId == null || _rng.nextDouble() < 0.5) {
          _localCallNext(q.estId, q.serviceId);
          changed = true;
        }
      }
      if (_rng.nextDouble() < 0.12 && q.waitingCount < 14) {
        q.lastIssued++;
        q.entries.add(QueueEntry(
          number: q.lastIssued,
          clientName: randomClientName(q.lastIssued),
          isWalkIn: _rng.nextBool(),
        ));
        changed = true;
      }
    }
    if (role == UserRole.provider) {
      for (final q in queuesOf(managedEstId)) {
        if (q.status == QueueStatus.open &&
            _rng.nextDouble() < 0.1 &&
            q.waitingCount < 14) {
          q.lastIssued++;
          q.entries.add(QueueEntry(
            number: q.lastIssued,
            clientName: randomClientName(q.lastIssued + 3),
          ));
          changed = true;
        }
      }
    }
    if (changed) notifyListeners();
  }

  void _seedHistory() {
    final now = DateTime.now();
    final past = [
      ('e3', 'generale', 18, TicketStatus.served, 5, 6),
      ('e1', 'ccp', 42, TicketStatus.served, 4, 12),
      ('e4', 'coupe', 9, TicketStatus.skipped, null, 20),
    ];
    for (final p in past) {
      final s = est(p.$1).service(p.$2);
      tickets.add(Ticket(
        id: 'T${_ticketSeq++}',
        estId: p.$1,
        serviceId: p.$2,
        number: p.$3,
        code: _code(s, p.$3),
        createdAt: now.subtract(Duration(days: p.$6)),
        initialAhead: 8,
        status: p.$4,
      )..rating = p.$5);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _debounce?.cancel();
    remote?.dispose();
    super.dispose();
  }
}

/// Makes [AppState] available to the whole widget tree and rebuilds
/// dependents when it notifies.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

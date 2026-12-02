import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dalti/app.dart';
import 'package:dalti/core/app_state.dart';
import 'package:dalti/core/prefs.dart';
import 'package:dalti/data/models.dart';
import 'package:dalti/screens/auth/login_screen.dart';

// These tests run the app in offline mode (no Supabase), on the dummy data.
// The same rules are enforced server-side by the SQL functions.

void main() {
  group('Queue logic (offline mode)', () {
    late AppState s;
    setUp(() async {
      s = AppState()..setDemoMode(false);
      await s.login('Amine Meziane', '+213 555 12 34 56');
      await s.chooseRole(UserRole.client);
    });
    tearDown(() => s.dispose());

    test('booking a ticket adds the client at the end of the line', () async {
      final before = s.queue('e1', 'ccp').waitingCount;
      final tk = await s.bookTicket('e1', 'ccp');
      expect(s.queue('e1', 'ccp').waitingCount, before + 1);
      expect(s.peopleAhead(tk), before);
      expect(tk.code.startsWith('A-'), isTrue);
    });

    test('only one active ticket per establishment', () async {
      await s.bookTicket('e1', 'ccp');
      expect(s.bookTicket('e1', 'colis'), throwsA(isA<String>()));
    });

    test('call next moves the line until the client is called, then served',
        () async {
      final tk = await s.bookTicket('e1', 'ccp');
      var guard = 0;
      while (tk.status == TicketStatus.waiting && guard++ < 100) {
        await s.callNext('e1', 'ccp');
      }
      expect(tk.status, TicketStatus.called);
      await s.callNext('e1', 'ccp');
      expect(tk.status, TicketStatus.served);
      expect(s.history.contains(tk), isTrue);
    });

    test('priority client is called before earlier normal clients', () async {
      final q = s.queue('e1', 'versement');
      final priorityAhead = q.entries
          .where((e) => e.isPriority && e.status == EntryStatus.waiting)
          .length;
      final normalAhead = q.waitingCount - priorityAhead;
      final tk = await s.bookTicket('e1', 'versement', priority: true);
      for (var i = 0; i <= priorityAhead; i++) {
        await s.callNext('e1', 'versement');
      }
      expect(tk.status, TicketStatus.called);
      expect(normalAhead, greaterThan(0)); // normal clients were skipped over
    });

    test('paused line refuses new tickets', () async {
      await s.setQueueStatus('e3', 'generale', QueueStatus.paused);
      expect(s.bookTicket('e3', 'generale'), throwsA(isA<String>()));
    });

    test('QR check-in validates codes of the establishment only', () async {
      final tk = await s.bookTicket('e1', 'ccp');
      expect(await s.checkIn('e1', tk.qrPayload), 'valid');
      expect(await s.checkIn('e1', tk.code), 'already');
      expect(await s.checkIn('e1', 'Z-999'), 'invalid');
      expect(tk.checkedIn, isTrue);
    });

    test('alert is sent when the client gets close to their turn', () async {
      final tk = await s.bookTicket('e1', 'ccp');
      var guard = 0;
      while (s.peopleAhead(tk) > s.alertThreshold && guard++ < 100) {
        await s.callNext('e1', 'ccp');
      }
      expect(tk.alertedSoon, isTrue);
      expect(s.notifications.any((n) => n.kind == NotifKind.soon), isTrue);
    });
  });

  group('Local preferences', () {
    test('theme, language and alerts are saved on the phone and restored',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await LocalPrefs.load();
      final a = AppState(prefs: prefs)..stopSimulation();
      a.setThemeMode(ThemeMode.dark);
      a.setLang('ar');
      a.setAlertThreshold(5);
      a.setSmsFallback(false);
      await a.login('Sarah Kaci', '+213 661 23 45 67');
      await a.chooseRole(UserRole.client);
      a.dispose();

      // "Restart" the app with the same storage.
      final b = AppState(prefs: await LocalPrefs.load())..stopSimulation();
      expect(b.themeMode, ThemeMode.dark);
      expect(b.lang, 'ar');
      expect(b.alertThreshold, 5);
      expect(b.smsFallback, isFalse);
      expect(b.loggedIn, isTrue);
      expect(b.userName, 'Sarah Kaci');
      expect(b.role, UserRole.client);

      await b.logout();
      final c = AppState(prefs: await LocalPrefs.load())..stopSimulation();
      expect(c.loggedIn, isFalse);
      expect(c.themeMode, ThemeMode.dark); // preferences survive logout
      b.dispose();
      c.dispose();
    });
  });

  test('Algerian mobile number validation', () {
    expect(LoginScreen.isValidAlgerianMobile('0555 12 34 56'), isTrue);
    expect(LoginScreen.isValidAlgerianMobile('661234567'), isTrue);
    expect(LoginScreen.isValidAlgerianMobile('0212345678'), isFalse);
    expect(LoginScreen.isValidAlgerianMobile('12345'), isFalse);
  });

  testWidgets('welcome screen shows and opens sign-up', (tester) async {
    final state = AppState()..setDemoMode(false);
    await tester.pumpWidget(DaltiApp(state: state));
    expect(find.text('dalti'), findsOneWidget);
    await tester.tap(find.text('Créer un compte').first);
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(2));
    state.stopSimulation();
  });
}

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/app_state.dart';
import 'core/config.dart';
import 'core/prefs.dart';
import 'data/remote.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Local preferences (theme, language, alerts, session) stored on the phone.
  final prefs = await LocalPrefs.load();

  // 2. Supabase (database + realtime). If it fails, the app runs offline
  //    on the built-in dummy data.
  DaltiRemote? remote;
  if (SupabaseConfig.enabled) {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        anonKey: SupabaseConfig.publishableKey,
      );
      remote = DaltiRemote(Supabase.instance.client);
    } catch (_) {
      remote = null;
    }
  }

  final state = AppState(prefs: prefs, remote: remote);
  runApp(DaltiApp(state: state));
  state.connect();
}

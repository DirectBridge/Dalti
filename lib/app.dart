import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_state.dart';
import 'core/theme.dart';
import 'data/models.dart';
import 'screens/auth/role_screen.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/client/client_shell.dart';
import 'screens/provider/provider_shell.dart';

class DaltiApp extends StatelessWidget {
  final AppState state;
  const DaltiApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    // System brightness is read here so "Système" follows the phone setting.
    final systemDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          AppColors.dark = switch (state.themeMode) {
            ThemeMode.dark => true,
            ThemeMode.light => false,
            ThemeMode.system => systemDark,
          };
          return MaterialApp(
            title: 'Dalti',
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: AppState.messengerKey,
            theme: buildTheme(),
            locale: Locale(state.lang),
            supportedLocales: const [Locale('fr'), Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: _root(),
          );
        },
      ),
    );
  }

  /// Simple state-based routing: welcome → login → role → shell.
  Widget _root() {
    if (!state.loggedIn) return const WelcomeScreen();
    switch (state.role) {
      case null:
        return const RoleScreen();
      case UserRole.client:
        return const ClientShell();
      case UserRole.provider:
        return const ProviderShell();
    }
  }
}

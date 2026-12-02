import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../auth/welcome_screen.dart';
import '../client/scan_join_screen.dart';

/// Provider settings: establishment QR poster, language, role, logout.
class ProviderSettingsScreen extends StatelessWidget {
  const ProviderSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // rebuild when light/dark mode changes
    final s = AppScope.of(context);
    final est = s.est(s.managedEstId);
    final code = ScanJoinScreen.codeOf(est.id);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        children: [
          PageHeader(eyebrow: est.name, title: s.t('settings')),
          // QR poster to display at the entrance so clients join remotely.
          AppCard(
            shadow: false,
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                QrImageView(
                    data: code,
                    version: QrVersions.auto,
                    size: 110,
                    backgroundColor: Colors.white),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(s.t('entrance_qr')),
                      const SizedBox(height: 6),
                      Text(code,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text(s.t('entrance_qr_desc'),
                          style: TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: AppColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Eyebrow(s.t('preferences_local')),
          const SizedBox(height: 10),
          GroupedList(children: [
            SettingsRow(
              icon: Icons.contrast_rounded,
              title: s.t('appearance'),
              subtitle: s.t('theme_${s.themeMode.name}'),
              trailing: const ThemeModeSelector(),
            ),
            SettingsRow(
              icon: Icons.language_rounded,
              title: s.t('language'),
              trailing: const LanguageToggle(),
            ),
            SettingsRow(
              icon: Icons.play_circle_outline_rounded,
              title: s.t('demo_mode'),
              subtitle: s.t('demo_desc_provider'),
              trailing: Switch(
                value: s.demoMode,
                activeTrackColor: AppColors.accent,
                onChanged: s.setDemoMode,
              ),
            ),
            const ConnectionRow(),
            SettingsRow(
              icon: Icons.swap_horiz_rounded,
              title: s.t('switch_role'),
              subtitle: s.t('switch_role_desc'),
              onTap: s.switchRole,
            ),
            SettingsRow(
              icon: Icons.info_outline_rounded,
              title: s.t('about'),
              subtitle: s.t('about_text'),
            ),
          ]),
          const SizedBox(height: 20),
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: s.logout,
            icon: const Icon(Icons.logout_rounded),
            label: Text(s.t('logout')),
          ),
        ],
      ),
    );
  }
}

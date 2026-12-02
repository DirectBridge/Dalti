import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../auth/welcome_screen.dart';

/// "Profil" tab = settings (matches the Paramètres frame of the design).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // rebuild when light/dark mode changes
    final s = AppScope.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          PageHeader(eyebrow: s.t('your_account'), title: s.t('settings')),
          AppCard(
            shadow: false,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                InitialsAvatar(s.displayName, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.displayName,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 3),
                      Text(s.phone,
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                              fontSize: 12, color: AppColors.muted)),
                    ],
                  ),
                ),
                StatusPill(s.t('role_client'), tone: Tone.accent),
              ],
            ),
          ),
          const SizedBox(height: 24),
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
              subtitle: const {
                'fr': 'Français',
                'ar': 'العربية',
                'en': 'English'
              }[s.lang],
              trailing: const LanguageToggle(),
            ),
            SettingsRow(
              icon: Icons.notifications_active_outlined,
              title: s.t('alert_threshold'),
              subtitle: '${s.alertThreshold} ${s.t('persons_left')}',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: s.alertThreshold > 1
                        ? () => s.setAlertThreshold(s.alertThreshold - 1)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                  ),
                  Text('${s.alertThreshold}',
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w800)),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: s.alertThreshold < 10
                        ? () => s.setAlertThreshold(s.alertThreshold + 1)
                        : null,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                ],
              ),
            ),
            SettingsRow(
              icon: Icons.sms_outlined,
              title: s.t('sms_fallback'),
              subtitle: s.t('sms_desc'),
              trailing: Switch(
                value: s.smsFallback,
                activeTrackColor: AppColors.accent,
                onChanged: s.setSmsFallback,
              ),
            ),
            SettingsRow(
              icon: Icons.play_circle_outline_rounded,
              title: s.t('demo_mode'),
              subtitle: s.t('demo_desc'),
              trailing: Switch(
                value: s.demoMode,
                activeTrackColor: AppColors.accent,
                onChanged: s.setDemoMode,
              ),
            ),
          ]),
          const SizedBox(height: 24),
          Eyebrow(s.t('account')),
          const SizedBox(height: 10),
          GroupedList(children: [
            const ConnectionRow(),
            SettingsRow(
              icon: Icons.swap_horiz_rounded,
              title: s.t('switch_role'),
              subtitle: s.t('switch_role_desc'),
              onTap: s.switchRole,
            ),
            SettingsRow(
              icon: Icons.shield_outlined,
              title: s.t('privacy'),
              subtitle: s.t('privacy_desc'),
              onTap: () {},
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

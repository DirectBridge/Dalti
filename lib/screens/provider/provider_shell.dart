import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import 'dashboard_screen.dart';
import 'provider_settings_screen.dart';
import 'scan_checkin_screen.dart';
import 'stats_screen.dart';

/// Establishment manager app: File · Scanner · Stats · Réglages.
class ProviderShell extends StatefulWidget {
  const ProviderShell({super.key});

  @override
  State<ProviderShell> createState() => _ProviderShellState();
}

class _ProviderShellState extends State<ProviderShell> {
  int _index = 0;
  String? _serviceId;

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // rebuild when light/dark mode changes
    final s = AppScope.of(context);
    final est = s.est(s.managedEstId);
    // Selected counter/service (reset if the managed establishment changed).
    if (_serviceId == null || !est.services.any((x) => x.id == _serviceId)) {
      _serviceId = est.services.first.id;
    }
    final waiting = s.totalWaiting(est.id);
    final pages = [
      DashboardScreen(
        serviceId: _serviceId!,
        onServiceChanged: (id) => setState(() => _serviceId = id),
      ),
      const ScanCheckinScreen(),
      const StatsScreen(),
      const ProviderSettingsScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.line))),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.accentSoft,
          height: 70,
          destinations: [
            NavigationDestination(
                icon: Badge(
                  isLabelVisible: waiting > 0,
                  label: Text('$waiting'),
                  child: const Icon(Icons.format_list_numbered_rounded),
                ),
                label: s.t('nav_dashboard')),
            NavigationDestination(
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: s.t('nav_scan')),
            NavigationDestination(
                icon: const Icon(Icons.insights_rounded),
                label: s.t('nav_stats')),
            NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                label: s.t('settings')),
          ],
        ),
      ),
    );
  }
}

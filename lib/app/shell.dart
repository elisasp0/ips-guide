import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/layout/responsive.dart';
import '../features/auth/application/auth_controller.dart';

/// Kerangka navigasi adaptif IPS-Guide.
/// Mobile: NavigationBar.
/// Web: NavigationRail.
/// Menu Admin hanya tersedia untuk akun Admin.
class AdaptiveShell extends ConsumerWidget {
  final int selectedIndex;
  final Widget child;

  const AdaptiveShell({
    super.key,
    required this.selectedIndex,
    required this.child,
  });

  static const _destinations = [
    (
      path: '/',
      label: 'Beranda',
      icon: Icons.home_outlined,
      selected: Icons.home,
    ),
    (
      path: '/layanan',
      label: 'Layanan',
      icon: Icons.list_alt_outlined,
      selected: Icons.list_alt,
    ),
    (
      path: '/panduan',
      label: 'Panduan',
      icon: Icons.route_outlined,
      selected: Icons.route,
    ),
    (
      path: '/riwayat',
      label: 'Riwayat',
      icon: Icons.history_outlined,
      selected: Icons.history,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lebar = MediaQuery.sizeOf(context).width;
    final auth = ref.watch(authControllerProvider);

    final isAdmin = auth.status == AuthStatus.masuk && auth.isAdmin;

    final destinations = [
      ..._destinations,
      if (isAdmin)
        (
          path: '/admin',
          label: 'Admin',
          icon: Icons.admin_panel_settings_outlined,
          selected: Icons.admin_panel_settings,
        ),
    ];

    final indexAktif = selectedIndex.clamp(0, destinations.length - 1);

    void bukaMenu(int index) {
      context.go(destinations[index].path);
    }

    // Tampilan web atau layar lebar.
    if (lebar >= kResponsiveBreakpoint) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: indexAktif,
              onDestinationSelected: bukaMenu,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selected),
                    label: Text(d.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    // Tampilan mobile atau layar kecil.
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: indexAktif,
        onDestinationSelected: bukaMenu,
        destinations: [
          for (final d in destinations)
            NavigationDestination(
              icon: Icon(d.icon),
              selectedIcon: Icon(d.selected),
              label: d.label,
            ),
        ],
      ),
    );
  }
}

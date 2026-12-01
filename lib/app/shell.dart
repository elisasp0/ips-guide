import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/layout/responsive.dart';

/// Kerangka navigasi adaptif — Minggu 12.
/// Mobile (<600 px): NavigationBar.
/// Web (>=600 px): NavigationRail.
///
/// Menu utama: Beranda, Layanan, Panduan, dan Riwayat.
class AdaptiveShell extends StatelessWidget {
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

    // Minggu 12 — Menu Riwayat Kebutuhan.
    (
      path: '/riwayat',
      label: 'Riwayat',
      icon: Icons.history_outlined,
      selected: Icons.history,
    ),
  ];

  void _go(BuildContext context, int index) =>
      context.go(_destinations[index].path);

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.sizeOf(context).width;

    // Tampilan web atau layar lebar.
    if (lebar >= kResponsiveBreakpoint) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex.clamp(0, _destinations.length - 1),
              onDestinationSelected: (i) => _go(context, i),
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final d in _destinations)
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
        selectedIndex: selectedIndex.clamp(0, _destinations.length - 1),
        onDestinationSelected: (i) => _go(context, i),
        destinations: [
          for (final d in _destinations)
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

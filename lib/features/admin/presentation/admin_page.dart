import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/layout/responsive.dart';
import '../application/admin_providers.dart';

/// Halaman administrasi IPS Guide - Minggu 15.
///
/// Mendukung Dashboard Pelayanan, Pengajuan Warga,
/// dan pengelolaan basis pengetahuan layanan.
class AdminPage extends ConsumerWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ringkasan = ref.watch(adminRingkasanProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Panduan')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kResultMaxWidth),
            child: ListView(
              padding: const EdgeInsets.all(kPagePadding),
              children: [
                Text(
                  'Panel Administrasi',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'IPS-Guide | Kelurahan Tegalsari',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Kelola pelayanan, pengajuan warga, '
                  'dan panduan layanan dalam satu halaman.',
                ),
                const SizedBox(height: 24),

                // Menu Dashboard Admin.
                Card(
                  child: ListTile(
                    key: const Key('admin-menu-dashboard'),
                    contentPadding: const EdgeInsets.all(16),
                    leading: Icon(
                      Icons.dashboard_outlined,
                      color: theme.colorScheme.primary,
                      size: 32,
                    ),
                    title: const Text(
                      'Dashboard Pelayanan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'Lihat KPI dan statistik pengajuan warga.',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      context.go('/admin/dashboard');
                    },
                  ),
                ),

                const SizedBox(height: 12),

                // Menu pengajuan warga.
                Card(
                  child: ListTile(
                    key: const Key('admin-menu-pengajuan'),
                    contentPadding: const EdgeInsets.all(16),
                    leading: Icon(
                      Icons.assignment_turned_in_outlined,
                      color: Colors.green.shade700,
                      size: 32,
                    ),
                    title: const Text(
                      'Pengajuan Warga',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'Setujui atau tolak pengajuan '
                      'dan berikan catatan.',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      context.go('/admin/pengajuan');
                    },
                  ),
                ),

                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),

                // Fitur Kelola Panduan sebelumnya.
                Text(
                  'Kelola Basis Pengetahuan',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  'Perubahan berlaku pada sesi panduan berikutnya. '
                  'Setiap penyimpanan divalidasi lebih dulu; bila '
                  'melanggar aturan basis pengetahuan, '
                  'penyimpanan ditolak.',
                  style: theme.textTheme.bodySmall,
                ),

                const SizedBox(height: 16),

                ...ringkasan.when<List<Widget>>(
                  loading: () => [
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ],

                  error: (e, _) => [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            const Icon(Icons.error_outline, size: 36),
                            const SizedBox(height: 12),
                            const Text('Gagal memuat data panduan.'),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              onPressed: () {
                                ref.invalidate(adminRingkasanProvider);
                              },
                              icon: const Icon(Icons.refresh),
                              label: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  data: (daftar) => [
                    if (daftar.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: Text('Belum ada data layanan.')),
                      ),

                    for (final r in daftar) ...[
                      Card(
                        child: ListTile(
                          key: Key('admin-layanan-${r.service.id}'),
                          onTap: () {
                            context.go('/admin/${r.service.id}');
                          },
                          leading: Icon(
                            r.sah
                                ? Icons.description_outlined
                                : Icons.error_outline,
                            color: r.sah ? null : AppColors.danger,
                          ),
                          title: Text(r.service.nama),
                          subtitle: Text(
                            r.sah
                                ? '${r.jumlahAturan} aturan · '
                                      '${r.jumlahPertanyaan} pertanyaan'
                                : 'Basis pengetahuan tidak valid',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: r.sah ? null : AppColors.danger,
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

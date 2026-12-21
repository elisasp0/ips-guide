import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/admin_dashboard_metrics.dart';
import '../application/admin_providers.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final daftarAsync = ref.watch(adminDaftarKebutuhanProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard Admin')),
      body: SafeArea(
        child: daftarAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'Dashboard gagal dimuat.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Periksa koneksi dan coba kembali.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () {
                      ref.invalidate(adminDaftarKebutuhanProvider);
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          ),
          data: (daftar) {
            final metrics = AdminDashboardMetrics.hitung(daftar);

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      'Dashboard Pelayanan',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'IPS-Guide | Kelurahan Tegalsari',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    const Row(
                      children: [
                        Icon(Icons.circle, color: Colors.green, size: 10),
                        SizedBox(width: 8),
                        Expanded(child: Text('Data pengajuan real-time')),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Kartu indikator utama.
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 800
                            ? 4
                            : constraints.maxWidth >= 280
                            ? 2
                            : 1;

                        return GridView.count(
                          crossAxisCount: columns,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 150,
                          children: [
                            _KpiCard(
                              judul: 'Total Pengajuan',
                              nilai: metrics.totalPengajuan,
                              icon: Icons.assignment_outlined,
                              warna: Colors.blue,
                            ),
                            _KpiCard(
                              judul: 'Menunggu',
                              nilai: metrics.jumlahMenunggu,
                              icon: Icons.schedule,
                              warna: Colors.orange,
                            ),
                            _KpiCard(
                              judul: 'Disetujui',
                              nilai: metrics.jumlahDisetujui,
                              icon: Icons.check_circle_outline,
                              warna: Colors.green,
                            ),
                            _KpiCard(
                              judul: 'Ditolak',
                              nilai: metrics.jumlahDitolak,
                              icon: Icons.cancel_outlined,
                              warna: Colors.red,
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Persentase kinerja pelayanan.
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kinerja Pelayanan',
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 20),
                            _Persentase(
                              judul: 'Tingkat Persetujuan',
                              nilai: metrics.tingkatPersetujuan,
                              warna: Colors.green,
                            ),
                            const SizedBox(height: 24),
                            _Persentase(
                              judul: 'Tingkat Penyelesaian',
                              nilai: metrics.tingkatPenyelesaian,
                              warna: Colors.blue,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '${metrics.jumlahDiproses} dari '
                              '${metrics.totalPengajuan} pengajuan '
                              'telah diproses.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Statistik pengajuan berdasarkan layanan.
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Statistik Pengajuan Layanan',
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Urutan layanan berdasarkan jumlah '
                              'pengajuan terbanyak.',
                            ),
                            const SizedBox(height: 20),
                            if (metrics.statistikLayanan.isEmpty)
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Text('Belum ada data pengajuan.'),
                                ),
                              )
                            else
                              for (final layanan in metrics.statistikLayanan)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(layanan.namaLayanan),
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            '${layanan.jumlah}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      LinearProgressIndicator(
                                        value: metrics.totalPengajuan == 0
                                            ? 0
                                            : layanan.jumlah /
                                                  metrics.totalPengajuan,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        backgroundColor: const Color(
                                          0xFFE5E7EB,
                                        ),
                                        minHeight: 10,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ],
                                  ),
                                ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Kartu indikator Dashboard.
class _KpiCard extends StatelessWidget {
  final String judul;
  final int nilai;
  final IconData icon;
  final Color warna;

  const _KpiCard({
    required this.judul,
    required this.nilai,
    required this.icon,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: warna, size: 28),
            const Spacer(),
            Text(
              '$nilai',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: warna,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(judul, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

/// Tampilan indikator persentase.
class _Persentase extends StatelessWidget {
  final String judul;
  final double nilai;
  final Color warna;

  const _Persentase({
    required this.judul,
    required this.nilai,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(judul)),
            Text(
              '${nilai.toStringAsFixed(1)}%',
              style: TextStyle(color: warna, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: (nilai / 100).clamp(0.0, 1.0).toDouble(),
          color: warna,
          backgroundColor: const Color(0xFFE5E7EB),
          minHeight: 12,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    );
  }
}

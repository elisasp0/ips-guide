import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/responsive.dart';
import '../../../data/providers.dart';
import '../../auth/application/auth_controller.dart';

/// H2 Beranda — Minggu 12.
/// Panduan langkah alur bisnis inti IPS Guide.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final auth = ref.watch(authControllerProvider);
    final nama = auth.user?.nama;
    final daftarKebutuhan = ref.watch(daftarKebutuhanProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('IPS-Guide'),
        actions: [
          IconButton(
            key: const Key('h2-keluar'),
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authControllerProvider.notifier).keluar(),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(kPagePadding),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    nama == null ? 'Selamat datang' : 'Selamat datang, $nama',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Panduan interaktif layanan administrasi '
                    'Kelurahan Tegalsari. Pilih layanan, jawab beberapa '
                    'pertanyaan, dan dapatkan daftar persyaratan serta '
                    'tahapan yang sesuai dengan kondisi Anda.',
                    style: theme.textTheme.bodyMedium,
                  ),

                  const SizedBox(height: 24),

                  // Minggu 12 — Panduan alur bisnis inti.
                  Card(
                    key: const Key('h2-panduan-langkah'),
                    color: theme.colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.route_outlined,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Panduan Langkah',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ikuti langkah berikut untuk menggunakan '
                            'layanan IPS Guide.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 16),

                          const _LangkahPanduan(
                            nomor: 1,
                            judul: 'Pilih layanan administrasi',
                          ),
                          const _LangkahPanduan(
                            nomor: 2,
                            judul: 'Jawab pertanyaan dan lihat hasil panduan',
                          ),
                          const _LangkahPanduan(
                            nomor: 3,
                            judul: 'Sampaikan kebutuhan kepada petugas',
                          ),
                          const _LangkahPanduan(
                            nomor: 4,
                            judul: 'Lihat riwayat kebutuhan',
                          ),
                          const _LangkahPanduan(
                            nomor: 5,
                            judul: 'Ubah atau hapus jika diperlukan',
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  FilledButton.icon(
                    onPressed: () => context.go('/layanan'),
                    icon: const Icon(Icons.explore_outlined),
                    label: const Text('Mulai Panduan'),
                  ),

                  const SizedBox(height: 24),
                  Text(
                    'Kebutuhan Terakhir',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),

                  daftarKebutuhan.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stackTrace) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.error_outline),
                        title: const Text('Gagal memuat kebutuhan'),
                        subtitle: const Text(
                          'Periksa koneksi internet dan coba kembali.',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.refresh),
                          tooltip: 'Coba lagi',
                          onPressed: () {
                            ref.invalidate(daftarKebutuhanProvider);
                          },
                        ),
                      ),
                    ),
                    data: (daftar) {
                      if (daftar.isEmpty) {
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.inbox_outlined),
                            title: const Text('Belum ada kebutuhan'),
                            subtitle: const Text(
                              'Sampaikan kebutuhan pertama Anda.',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.go('/kebutuhan'),
                          ),
                        );
                      }

                      final terbaru = daftar.reduce(
                        (a, b) => a.dibuatPada.isAfter(b.dibuatPada) ? a : b,
                      );

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.history),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      terbaru.serviceNama,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                  Chip(label: Text(terbaru.status)),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text('Pemohon: ${terbaru.namaPemohon}'),
                              const SizedBox(height: 8),
                              Text(
                                terbaru.pesan,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () => context.go('/riwayat'),
                                  icon: const Icon(Icons.arrow_forward),
                                  label: const Text('Lihat Semua Kebutuhan'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),
                  Text(
                    'Layanan yang tersedia',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),

                  _KartuLayanan(
                    ikon: Icons.badge_outlined,
                    judul: 'Kartu Tanda Penduduk Elektronik',
                    onTap: () => context.go('/panduan/ktp'),
                  ),
                  _KartuLayanan(
                    ikon: Icons.family_restroom_outlined,
                    judul: 'Kartu Keluarga',
                    onTap: () => context.go('/panduan/kk'),
                  ),
                  _KartuLayanan(
                    ikon: Icons.home_outlined,
                    judul: 'Surat Keterangan Domisili',
                    onTap: () => context.go('/panduan/domisili'),
                  ),

                  const SizedBox(height: 24),
                  Text('Bantuan', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),

                  // Pintu masuk form kebutuhan warga.
                  Card(
                    child: ListTile(
                      key: const Key('h2-sampaikan-kebutuhan'),
                      onTap: () => context.go('/kebutuhan'),
                      leading: const Icon(Icons.support_agent_outlined),
                      title: const Text('Sampaikan Kebutuhan'),
                      subtitle: const Text(
                        'Tulis pertanyaan atau kebutuhan Anda untuk petugas.',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                    ),
                  ),

                  // Menu admin tetap dipertahankan.
                  if (auth.isAdmin) ...[
                    const SizedBox(height: 24),
                    Text('Administrasi', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Card(
                      child: ListTile(
                        key: const Key('h2-kelola-panduan'),
                        onTap: () => context.go('/admin'),
                        leading: const Icon(Icons.tune_outlined),
                        title: const Text('Kelola Panduan'),
                        subtitle: const Text(
                          'Tambah, ubah, atau nonaktifkan aturan panduan.',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                  Text(
                    'Informasi di aplikasi ini bersifat panduan dan belum '
                    'menggantikan konfirmasi resmi petugas kelurahan.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Widget reusable untuk setiap langkah panduan.
class _LangkahPanduan extends StatelessWidget {
  final int nomor;
  final String judul;

  const _LangkahPanduan({required this.nomor, required this.judul});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            child: Text(
              '$nomor',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              judul,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuLayanan extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final VoidCallback onTap;

  const _KartuLayanan({
    required this.ikon,
    required this.judul,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Icon(ikon),
        title: Text(judul),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

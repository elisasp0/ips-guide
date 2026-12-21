import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/kebutuhan_warga.dart';
import '../application/admin_providers.dart';

class AdminPengajuanPage extends ConsumerStatefulWidget {
  const AdminPengajuanPage({super.key});

  @override
  ConsumerState<AdminPengajuanPage> createState() => _AdminPengajuanPageState();
}

class _AdminPengajuanPageState extends ConsumerState<AdminPengajuanPage> {
  String _filter = 'Semua';
  final Set<String> _sedangDiproses = {};

  Color _warnaStatus(String status) {
    switch (status) {
      case KebutuhanWarga.statusDisetujui:
        return Colors.green;
      case KebutuhanWarga.statusDitolak:
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String _formatTanggal(DateTime tanggal) {
    final hari = tanggal.day.toString().padLeft(2, '0');
    final bulan = tanggal.month.toString().padLeft(2, '0');

    return '$hari/$bulan/${tanggal.year}';
  }

  Future<void> _proses(
    KebutuhanWarga kebutuhan, {
    required bool setujui,
  }) async {
    if (_sedangDiproses.contains(kebutuhan.id)) {
      return;
    }

    final catatan = await showDialog<String>(
      context: context,
      builder: (context) => _DialogKeputusan(
        setujui: setujui,
        namaPemohon: kebutuhan.namaPemohon,
      ),
    );

    if (catatan == null || !mounted) {
      return;
    }

    if (_sedangDiproses.contains(kebutuhan.id)) {
      return;
    }

    setState(() {
      _sedangDiproses.add(kebutuhan.id);
    });

    try {
      final repo = ref.read(adminKebutuhanRepositoryProvider);

      if (setujui) {
        await repo.setujui(id: kebutuhan.id, catatan: catatan);
      } else {
        await repo.tolak(id: kebutuhan.id, catatan: catatan);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            setujui
                ? 'Pengajuan berhasil disetujui.'
                : 'Pengajuan berhasil ditolak.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pengajuan gagal diproses. '
            'Periksa koneksi atau status pengajuan.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _sedangDiproses.remove(kebutuhan.id);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final daftarAsync = ref.watch(adminDaftarKebutuhanProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengajuan Warga')),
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
                  const Text('Daftar pengajuan gagal dimuat.'),
                  const SizedBox(height: 12),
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
            final hasil = _filter == 'Semua'
                ? daftar
                : daftar.where((item) => item.status == _filter).toList();

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      'Kelola Pengajuan Warga',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tinjau kebutuhan warga dan berikan '
                      'keputusan persetujuan atau penolakan.',
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final status in [
                          'Semua',
                          KebutuhanWarga.statusMenunggu,
                          KebutuhanWarga.statusDisetujui,
                          KebutuhanWarga.statusDitolak,
                        ])
                          ChoiceChip(
                            label: Text(status),
                            selected: _filter == status,
                            onSelected: (_) {
                              setState(() {
                                _filter = status;
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Menampilkan ${hasil.length} '
                      'dari ${daftar.length} pengajuan.',
                    ),
                    const SizedBox(height: 12),
                    if (hasil.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Icon(Icons.inbox_outlined, size: 48),
                            SizedBox(height: 12),
                            Text('Tidak ada pengajuan.'),
                          ],
                        ),
                      )
                    else
                      for (final kebutuhan in hasil) _kartuPengajuan(kebutuhan),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _kartuPengajuan(KebutuhanWarga kebutuhan) {
    final theme = Theme.of(context);
    final warna = _warnaStatus(kebutuhan.status);
    final sibuk = _sedangDiproses.contains(kebutuhan.id);

    return Card(
      key: Key('admin-pengajuan-${kebutuhan.id}'),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  kebutuhan.namaPemohon,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Chip(
                  label: Text(kebutuhan.status, style: TextStyle(color: warna)),
                  side: BorderSide(color: warna),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(kebutuhan.serviceNama, style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              'Tanggal: ${_formatTanggal(kebutuhan.dibuatPada)}',
              style: theme.textTheme.bodySmall,
            ),
            const Divider(height: 28),
            const Text(
              'Pesan warga:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(kebutuhan.pesan),

            if (kebutuhan.sudahDiproses) ...[
              const Divider(height: 28),
              const Text(
                'Catatan Admin:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                kebutuhan.catatanAdmin?.trim().isNotEmpty == true
                    ? kebutuhan.catatanAdmin!
                    : 'Tidak ada catatan tambahan.',
              ),
              if (kebutuhan.diprosesPada != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Diproses pada: '
                  '${_formatTanggal(kebutuhan.diprosesPada!)}',
                ),
              ],
            ],

            if (kebutuhan.isMenunggu) ...[
              const SizedBox(height: 20),
              if (sibuk)
                const Center(child: CircularProgressIndicator())
              else
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      key: Key('setujui-${kebutuhan.id}'),
                      onPressed: () {
                        _proses(kebutuhan, setujui: true);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.check),
                      label: const Text('Setujui'),
                    ),
                    OutlinedButton.icon(
                      key: Key('tolak-${kebutuhan.id}'),
                      onPressed: () {
                        _proses(kebutuhan, setujui: false);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
                      ),
                      icon: const Icon(Icons.close),
                      label: const Text('Tolak'),
                    ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DialogKeputusan extends StatefulWidget {
  final bool setujui;
  final String namaPemohon;

  const _DialogKeputusan({required this.setujui, required this.namaPemohon});

  @override
  State<_DialogKeputusan> createState() => _DialogKeputusanState();
}

class _DialogKeputusanState extends State<_DialogKeputusan> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.setujui ? 'Setujui Pengajuan' : 'Tolak Pengajuan'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 420,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pemohon: ${widget.namaPemohon}'),
                const SizedBox(height: 12),
                Text(
                  widget.setujui
                      ? 'Tambahkan catatan jika diperlukan.'
                      : 'Masukkan alasan penolakan minimal '
                            '5 karakter.',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('admin-catatan'),
                  controller: _controller,
                  maxLines: 4,
                  maxLength: 300,
                  decoration: InputDecoration(
                    labelText: widget.setujui
                        ? 'Catatan Admin (opsional)'
                        : 'Alasan penolakan',
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final isi = value?.trim() ?? '';

                    if (!widget.setujui && isi.length < 5) {
                      return 'Alasan minimal 5 karakter.';
                    }

                    if (isi.length > 300) {
                      return 'Catatan maksimal 300 karakter.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  'Keputusan yang sudah disimpan tidak '
                  'dapat diubah kembali melalui aplikasi.',
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('admin-konfirmasi-keputusan'),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(_controller.text.trim());
            }
          },
          style: FilledButton.styleFrom(
            backgroundColor: widget.setujui
                ? Colors.green.shade700
                : Colors.red.shade700,
            foregroundColor: Colors.white,
          ),
          child: Text(widget.setujui ? 'Setujui' : 'Tolak'),
        ),
      ],
    );
  }
}

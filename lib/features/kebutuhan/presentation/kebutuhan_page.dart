import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/layout/responsive.dart';
import '../../../data/providers.dart';
import '../../../data/repositories/kebutuhan_repository.dart';
import '../../../domain/entities/guidance_service.dart';
import '../../../domain/entities/kebutuhan_warga.dart';

/// Menyaring kebutuhan berdasarkan nama, layanan, pesan, tanggal, dan status.
/// Fungsi murni ini dapat diuji tanpa membangun widget atau mengakses Firestore.
List<KebutuhanWarga> saringKebutuhan(
  List<KebutuhanWarga> daftar, {
  String kataKunci = '',
  String status = 'Semua',
}) {
  final kunci = kataKunci.trim().toLowerCase();
  return daftar.where((k) {
    final cocokStatus =
        status == 'Semua' || k.status.toLowerCase() == status.toLowerCase();
    if (!cocokStatus) return false;
    if (kunci.isEmpty) return true;

    final tanggal =
        '${k.dibuatPada.day.toString().padLeft(2, '0')}/'
        '${k.dibuatPada.month.toString().padLeft(2, '0')}/'
        '${k.dibuatPada.year}';
    return k.namaPemohon.toLowerCase().contains(kunci) ||
        k.serviceNama.toLowerCase().contains(kunci) ||
        k.pesan.toLowerCase().contains(kunci) ||
        tanggal.toLowerCase().contains(kunci) ||
        k.dibuatPada.toIso8601String().toLowerCase().contains(kunci);
  }).toList();
}

/// Menghitung jumlah setiap status dari seluruh daftar sebelum difilter.
Map<String, int> hitungStatusKebutuhan(List<KebutuhanWarga> daftar) {
  final hasil = <String, int>{};
  for (final kebutuhan in daftar) {
    final status = kebutuhan.status.trim().isEmpty
        ? KebutuhanWarga.statusMenunggu
        : kebutuhan.status;
    hasil[status] = (hasil[status] ?? 0) + 1;
  }
  return hasil;
}

/// H7 Sampaikan Kebutuhan â€” form warga (Modul Minggu 7).
///
/// Memenuhi luaran pertemuan 7:
/// - **tiga kolom dari dua jenis input**: nama (teks), jenis layanan
///   (dropdown), pesan (teks multiline);
/// - **setiap kolom punya validator** dengan pesan yang menyebut kolomnya;
/// - **pesan status berhasil dan gagal** lewat `SnackBar`;
/// - **data valid tampil di halaman riwayat** setelah pengiriman,
///   menggunakan Cloud Firestore dan difilter berdasarkan akun warga.
///
/// Halaman ini tidak menyimpan NIK/KK atau dokumen apa pun; hanya nama,
/// layanan, dan pesan bebas (Â§1.4 dokumen arsitektur).
class KebutuhanPage extends ConsumerStatefulWidget {
  final bool riwayat;
  final String? initialServiceId;

  const KebutuhanPage({super.key, this.riwayat = false, this.initialServiceId});

  @override
  ConsumerState<KebutuhanPage> createState() => _KebutuhanPageState();
}

class _KebutuhanPageState extends ConsumerState<KebutuhanPage> {
  /// Nama orang tidak memuat angka; dipakai sebagai aturan format.
  static final RegExp _polaAngka = RegExp(r'[0-9]');

  /// Bukan `final`: setelah penyimpanan berhasil, form diganti dengan instance
  /// baru supaya seluruh kolom (dan pesan galatnya) benar-benar bersih.
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nama = TextEditingController();
  final TextEditingController _pesan = TextEditingController();
  final TextEditingController _pencarian = TextEditingController();

  String? _serviceId;
  String _kataKunci = '';
  String _filterStatus = 'Semua';
  bool _mengirim = false;

  @override
  void initState() {
    super.initState();
    _serviceId = widget.initialServiceId;
  }

  @override
  void dispose() {
    _nama.dispose();
    _pesan.dispose();
    _pencarian.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------- validasi

  String? _validasiNama(String? nilai) {
    final teks = (nilai ?? '').trim();
    if (teks.isEmpty) return 'Nama pemohon wajib diisi.';
    if (teks.length < 3) return 'Nama minimal 3 karakter.';
    if (teks.length > 60) return 'Nama maksimal 60 karakter.';
    if (_polaAngka.hasMatch(teks)) return 'Nama tidak boleh mengandung angka.';
    return null;
  }

  String? _validasiLayanan(String? nilai) =>
      (nilai == null || nilai.isEmpty) ? 'Pilih jenis layanan.' : null;

  String? _validasiPesan(String? nilai) {
    final teks = (nilai ?? '').trim();
    if (teks.isEmpty) return 'Pesan atau kebutuhan wajib diisi.';
    if (teks.length < 10) return 'Pesan minimal 10 karakter.';
    return null;
  }

  // --------------------------------------------------------------- kirim

  Future<void> _kirim(List<GuidanceService> layanan) async {
    final messenger = ScaffoldMessenger.of(context);
    // Pesan lama tidak boleh menahan pesan baru (Modul Minggu 7 Â§4).
    messenger.hideCurrentSnackBar();

    if (!(_formKey.currentState?.validate() ?? false)) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Periksa kembali isian yang ditandai merah.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    GuidanceService? dipilih;
    for (final s in layanan) {
      if (s.id == _serviceId) dipilih = s;
    }
    if (dipilih == null) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Jenis layanan tidak dikenal. Muat ulang halaman.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() => _mengirim = true);
    try {
      await ref
          .read(kebutuhanRepositoryProvider)
          .kirim(
            namaPemohon: _nama.text,
            serviceId: dipilih.id,
            serviceNama: dipilih.nama,
            pesan: _pesan.text,
          );

      if (!mounted) return;

      // Kosongkan kolom LALU ganti form dengan instance baru.
      //
      // `reset()` saja tidak cukup: dengan `autovalidateMode.onUserInteraction`
      // form masih mengingat bahwa pengguna pernah berinteraksi, sehingga
      // pengosongan kolom langsung memunculkan pesan "wajib diisi" padahal
      // pengiriman baru saja berhasil. GlobalKey baru membuat seluruh keadaan
      // kolom (termasuk penanda interaksi) dimulai dari nol.
      _nama.clear();
      _pesan.clear();
      setState(() {
        _serviceId = null;
        _mengirim = false;
        _formKey = GlobalKey<FormState>();
      });
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Kebutuhan terkirim. Petugas akan menindaklanjuti.'),
        ),
      );
      context.go('/riwayat');
    } on KebutuhanException catch (e) {
      if (!mounted) return;
      setState(() => _mengirim = false);
      messenger.showSnackBar(
        SnackBar(content: Text(e.pesan), backgroundColor: AppColors.danger),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _mengirim = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan. Periksa koneksi lalu coba lagi.'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  // --------------------------------------------------------- EDIT KEBUTUHAN

  Future<void> _ubah(KebutuhanWarga kebutuhan) async {
    if (!kebutuhan.bisaDiubah) return;

    List<GuidanceService> layanan;

    try {
      layanan = await ref.read(servicesProvider.future);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memuat pilihan layanan.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    if (!mounted) return;

    final namaController = TextEditingController(text: kebutuhan.namaPemohon);
    final pesanController = TextEditingController(text: kebutuhan.pesan);
    final formKey = GlobalKey<FormState>();

    String? serviceId = layanan.any((s) => s.id == kebutuhan.serviceId)
        ? kebutuhan.serviceId
        : null;

    bool menyimpan = false;

    final berhasil = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Kebutuhan'),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: namaController,
                          decoration: const InputDecoration(
                            labelText: 'Nama pemohon',
                          ),
                          validator: _validasiNama,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: serviceId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Jenis layanan',
                          ),
                          items: [
                            for (final s in layanan)
                              DropdownMenuItem(
                                value: s.id,
                                child: Text(s.nama),
                              ),
                          ],
                          onChanged: menyimpan
                              ? null
                              : (nilai) {
                                  setDialogState(() => serviceId = nilai);
                                },
                          validator: _validasiLayanan,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: pesanController,
                          maxLines: 4,
                          maxLength: 300,
                          decoration: const InputDecoration(
                            labelText: 'Pesan atau kebutuhan',
                          ),
                          validator: _validasiPesan,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: menyimpan
                      ? null
                      : () => Navigator.pop(dialogContext, false),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: menyimpan
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }

                          final dipilih = layanan.where(
                            (s) => s.id == serviceId,
                          );

                          if (dipilih.isEmpty) return;

                          setDialogState(() => menyimpan = true);

                          try {
                            await ref
                                .read(kebutuhanRepositoryProvider)
                                .ubah(
                                  id: kebutuhan.id,
                                  namaPemohon: namaController.text,
                                  serviceId: dipilih.first.id,
                                  serviceNama: dipilih.first.nama,
                                  pesan: pesanController.text,
                                );

                            if (!mounted || !dialogContext.mounted) return;
                            ref.invalidate(daftarKebutuhanProvider);

                            Navigator.pop(dialogContext, true);
                          } catch (e) {
                            if (!mounted || !dialogContext.mounted) return;

                            setDialogState(() => menyimpan = false);

                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text(
                                  e is KebutuhanException
                                      ? e.pesan
                                      : 'Gagal mengubah kebutuhan.',
                                ),
                                backgroundColor: AppColors.danger,
                              ),
                            );
                          }
                        },
                  child: menyimpan
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan Perubahan'),
                ),
              ],
            );
          },
        );
      },
    );

    namaController.dispose();
    pesanController.dispose();

    if (!mounted) return;

    if (berhasil == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kebutuhan berhasil diperbarui.')),
      );
    }
  }

  // -------------------------------------------------------- HAPUS KEBUTUHAN

  Future<void> _hapus(KebutuhanWarga kebutuhan) async {
    if (!kebutuhan.bisaDiubah) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kebutuhan?'),
        content: Text(
          'Apakah kamu yakin ingin menghapus kebutuhan '
          'milik ${kebutuhan.namaPemohon}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !mounted) return;

    try {
      await ref.read(kebutuhanRepositoryProvider).hapus(id: kebutuhan.id);

      if (!mounted) return;

      ref.invalidate(daftarKebutuhanProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kebutuhan berhasil dihapus.')),
      );
    } on KebutuhanException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.pesan), backgroundColor: AppColors.danger),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menghapus kebutuhan.'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  // ----------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (widget.riwayat) {
      return Scaffold(
        appBar: AppBar(title: const Text('Riwayat Kebutuhan')),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(kPagePadding),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.icon(
                      onPressed: () => context.go('/kebutuhan'),
                      icon: const Icon(Icons.add),
                      label: const Text('Sampaikan Kebutuhan Baru'),
                    ),
                    const SizedBox(height: 24),
                    _bagianDaftar(theme),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    final servicesAsync = ref.watch(servicesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sampaikan Kebutuhan'),
        leading: IconButton(
          tooltip: 'Kembali ke Beranda',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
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
                  Text(
                    'Tulis pertanyaan atau kebutuhan Anda untuk petugas '
                    'kelurahan. Data akan disimpan di server dan dapat '
                    'dilihat kembali melalui akun Anda.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  servicesAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (e, _) => Card(
                      child: Padding(
                        padding: const EdgeInsets.all(kPagePadding),
                        child: Column(
                          children: [
                            const Icon(Icons.error_outline, size: 36),
                            const SizedBox(height: 8),
                            Text(
                              'Daftar gagal dimuat.',
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Periksa koneksi internet dan coba kembali.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              key: const Key('layanan-coba-lagi'),
                              onPressed: () {
                                ref.invalidate(servicesProvider);
                              },
                              icon: const Icon(Icons.refresh),
                              label: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    data: (layanan) => _formulir(theme, layanan),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/riwayat'),
                    icon: const Icon(Icons.history),
                    label: const Text('Lihat Riwayat Kebutuhan'),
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

  Widget _formulir(ThemeData theme, List<GuidanceService> layanan) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(kPagePadding),
        child: Form(
          key: _formKey,
          // Pesan galat ikut diperbarui saat pengguna memperbaiki isian
          // (Modul Minggu 7 Â§4) sehingga pesan lama tidak tertinggal.
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('h7-nama'),
                controller: _nama,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Nama pemohon'),
                validator: _validasiNama,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const Key('h7-layanan'),
                initialValue: layanan.any((s) => s.id == _serviceId)
                    ? _serviceId
                    : null,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Jenis layanan'),

                items: [
                  for (final s in layanan)
                    DropdownMenuItem<String>(value: s.id, child: Text(s.nama)),
                ],
                onChanged: _mengirim
                    ? null
                    : (nilai) => setState(() => _serviceId = nilai),
                validator: _validasiLayanan,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('h7-pesan'),
                controller: _pesan,
                maxLines: 4,
                maxLength: 300,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Pesan atau kebutuhan',
                  alignLabelWithHint: true,
                  hintText:
                      'Contoh: saya perlu memperbarui alamat pada KK '
                      'karena baru pindah rumah.',
                ),
                validator: _validasiPesan,
              ),
              const SizedBox(height: 4),
              // Tombol tetap aktif meski isian belum lengkap: pengguna selalu
              // mendapat penjelasan mengapa data belum terkirim.
              FilledButton(
                key: const Key('h7-kirim'),
                onPressed: _mengirim ? null : () => _kirim(layanan),
                child: _mengirim
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Kirim'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bagianDaftar(ThemeData theme) {
    final daftarAsync = ref.watch(daftarKebutuhanProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Daftar kebutuhan terkirim', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        daftarAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          ),

          error: (e, _) => Card(
            child: Padding(
              padding: const EdgeInsets.all(kPagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daftar gagal dimuat.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Periksa koneksi internet dan coba kembali.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      key: const Key('riwayat-coba-lagi'),
                      onPressed: () {
                        ref.invalidate(daftarKebutuhanProvider);
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          data: (daftar) {
            final jumlahStatus = hitungStatusKebutuhan(daftar);
            final statusTersedia = jumlahStatus.keys.toList()..sort();
            final hasil = saringKebutuhan(
              daftar,
              kataKunci: _kataKunci,
              status: _filterStatus,
            );
            final filterAktif =
                _kataKunci.trim().isNotEmpty || _filterStatus != 'Semua';

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Ringkasan dihitung dari seluruh data, bukan hasil filter.
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _kartuRingkasan(
                      theme,
                      'Total kebutuhan',
                      daftar.length,
                      Icons.assignment_outlined,
                    ),
                    for (final status in statusTersedia)
                      _kartuRingkasan(
                        theme,
                        status,
                        jumlahStatus[status] ?? 0,
                        Icons.label_outline,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const Key('pencarian-kebutuhan'),
                  controller: _pencarian,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Cari nama, layanan, pesan, atau tanggal...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _kataKunci.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _pencarian.clear();
                              setState(() => _kataKunci = '');
                            },
                          ),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (nilai) => setState(() => _kataKunci = nilai),
                ),
                const SizedBox(height: 12),
                Text('Filter status', style: theme.textTheme.titleSmall),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    FilterChip(
                      key: const Key('filter-status-semua'),
                      label: Text('Semua (${daftar.length})'),
                      selected: _filterStatus == 'Semua',
                      onSelected: (_) =>
                          setState(() => _filterStatus = 'Semua'),
                    ),
                    for (final status in statusTersedia)
                      FilterChip(
                        key: Key('filter-status-${status.toLowerCase()}'),
                        label: Text('$status (${jumlahStatus[status] ?? 0})'),
                        selected: _filterStatus == status,
                        onSelected: (_) =>
                            setState(() => _filterStatus = status),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '${hasil.length} dari ${daftar.length} kebutuhan ditampilkan',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                if (daftar.isEmpty)
                  const _KeadaanKosong()
                else if (hasil.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(kPagePadding),
                      child: Column(
                        children: [
                          const Icon(Icons.search_off, size: 36),
                          const SizedBox(height: 8),
                          Text(
                            filterAktif
                                ? 'Tidak ada kebutuhan yang cocok.\nUbah kata kunci atau filter.'
                                : 'Belum ada kebutuhan yang dikirim.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final duaKolom = constraints.maxWidth >= 860;
                      if (!duaKolom) {
                        return Column(
                          children: [
                            for (final k in hasil) ...[
                              _KartuKebutuhan(
                                kebutuhan: k,
                                onEdit: () => _ubah(k),
                                onDelete: () => _hapus(k),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ],
                        );
                      }

                      final lebarKartu = (constraints.maxWidth - 12) / 2;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final k in hasil)
                            SizedBox(
                              width: lebarKartu,
                              child: _KartuKebutuhan(
                                kebutuhan: k,
                                onEdit: () => _ubah(k),
                                onDelete: () => _hapus(k),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _kartuRingkasan(
    ThemeData theme,
    String judul,
    int jumlah,
    IconData ikon,
  ) {
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(ikon, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(jumlah.toString(), style: theme.textTheme.headlineSmall),
              Text(judul, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// Keadaan kosong daftar â€” dipakai sebelum ada data (Modul Minggu 6).
class _KeadaanKosong extends StatelessWidget {
  const _KeadaanKosong();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(kPagePadding),
        child: Column(
          children: [
            const Icon(Icons.inbox_outlined, size: 40),
            const SizedBox(height: 8),
            Text(
              'Belum ada kebutuhan yang dikirim.',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Tekan Sampaikan Kebutuhan Baru untuk mengirim kebutuhan.',
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu baris daftar kebutuhan yang sudah terkirim.

class _KartuKebutuhan extends StatelessWidget {
  final KebutuhanWarga kebutuhan;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _KartuKebutuhan({
    required this.kebutuhan,
    required this.onEdit,
    required this.onDelete,
  });

  static String _waktu(DateTime d) {
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(d.day)}/${dua(d.month)}/${d.year} '
        '${dua(d.hour)}:${dua(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bisaDiubah = kebutuhan.bisaDiubah;

    return Card(
      key: Key('kebutuhan-${kebutuhan.id}'),
      child: Padding(
        padding: const EdgeInsets.all(kPagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    kebutuhan.namaPemohon,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  _waktu(kebutuhan.dibuatPada),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: Text(
                    kebutuhan.serviceNama,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Chip(
                  label: Text(kebutuhan.status),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: kebutuhan.isDisetujui
                      ? Colors.green.shade100
                      : kebutuhan.isDitolak
                      ? Colors.red.shade100
                      : Colors.orange.shade100,
                  side: BorderSide.none,
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(kebutuhan.pesan, style: theme.textTheme.bodyMedium),

            if (kebutuhan.diubahPada != null) ...[
              const SizedBox(height: 8),
              Text(
                'Terakhir diubah: ${_waktu(kebutuhan.diubahPada!)}',
                style: theme.textTheme.bodySmall,
              ),
            ],

            if (kebutuhan.sudahDiproses) ...[
              const SizedBox(height: 12),
              const Divider(),
              Text('Catatan Admin', style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(
                (kebutuhan.catatanAdmin ?? '').trim().isEmpty
                    ? 'Tidak ada catatan tambahan.'
                    : kebutuhan.catatanAdmin!,
                key: Key('catatan-admin-${kebutuhan.id}'),
                style: theme.textTheme.bodyMedium,
              ),
              if (kebutuhan.diprosesPada != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Diproses pada: ${_waktu(kebutuhan.diprosesPada!)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],

            if (bisaDiubah) ...[
              const SizedBox(height: 12),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: onDelete,
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus'),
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

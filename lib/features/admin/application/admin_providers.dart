import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../data/repositories/admin_kebutuhan_repository.dart';
import '../../../data/repositories/knowledge_base_repository.dart';
import '../../../domain/entities/guidance_service.dart';
import '../../../domain/entities/kebutuhan_warga.dart';
import '../../../domain/entities/knowledge_base.dart';
import '../../auth/application/auth_controller.dart';

/// Ringkasan satu layanan untuk halaman Kelola Panduan.
class RingkasanLayanan {
  final GuidanceService service;
  final int jumlahAturan;
  final int jumlahPertanyaan;
  final bool sah;

  const RingkasanLayanan({
    required this.service,
    required this.jumlahAturan,
    required this.jumlahPertanyaan,
    required this.sah,
  });
}

/// Daftar layanan beserta jumlah aturan dan pertanyaan.
final adminRingkasanProvider = FutureProvider<List<RingkasanLayanan>>((
  ref,
) async {
  final repo = await ref.watch(repositoryProvider.future);
  final services = await repo.loadServices();
  final hasil = <RingkasanLayanan>[];

  for (final s in services) {
    try {
      final kb = await repo.loadService(s.id);

      hasil.add(
        RingkasanLayanan(
          service: s,
          jumlahAturan: kb.rules.length,
          jumlahPertanyaan: kb.questions.length,
          sah: true,
        ),
      );
    } on KnowledgeBaseException {
      hasil.add(
        RingkasanLayanan(
          service: s,
          jumlahAturan: 0,
          jumlahPertanyaan: 0,
          sah: false,
        ),
      );
    }
  }

  return hasil;
});

/// Basis pengetahuan satu layanan untuk halaman Admin.
final adminKbProvider = FutureProvider.family<KnowledgeBase, String>((
  ref,
  serviceId,
) async {
  final repo = await ref.watch(repositoryProvider.future);

  return repo.loadService(serviceId);
});

// ============================================================
// MINGGU 15 - PENGELOLAAN PENGAJUAN WARGA
// ============================================================

/// Repository khusus Admin.
final adminKebutuhanRepositoryProvider = Provider<AdminKebutuhanRepository>((
  ref,
) {
  return AdminKebutuhanRepository();
});

/// Memantau seluruh pengajuan warga secara real-time.
/// Hanya dapat diakses oleh pengguna dengan role Admin.
final adminDaftarKebutuhanProvider =
    StreamProvider.autoDispose<List<KebutuhanWarga>>((ref) {
      final auth = ref.watch(authControllerProvider);

      if (auth.status != AuthStatus.masuk || !auth.isAdmin) {
        return Stream<List<KebutuhanWarga>>.error(
          StateError('Akses hanya diperbolehkan untuk Admin.'),
        );
      }

      final repo = ref.watch(adminKebutuhanRepositoryProvider);

      return repo.pantauSemua();
    }, retry: (retryCount, error) => null);

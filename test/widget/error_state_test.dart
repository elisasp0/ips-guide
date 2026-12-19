import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ips_guide/app/app.dart';
import 'package:ips_guide/app/router.dart';
import 'package:ips_guide/data/providers.dart';
import 'package:ips_guide/data/repositories/in_memory_kebutuhan_repository.dart';
import 'package:ips_guide/data/repositories/knowledge_base_repository.dart';
import 'package:ips_guide/domain/entities/kebutuhan_warga.dart';

import '../support/widget_utils.dart';

/// Pengujian Error State IPS Guide.
/// Dibuat pada Minggu 12 dan diperbarui pada Minggu 14.
///
/// Menguji tampilan ketika provider berada dalam
/// kondisi error tanpa mengakses Firebase asli.
void main() {
  setUpAll(siapkanRepository);

  ProviderContainer buatContainerError() {
    return ProviderContainer(
      overrides: [
        repositoryProvider.overrideWithValue(
          AsyncData<KnowledgeBaseRepository>(testRepository),
        ),
        authRepositoryProvider.overrideWithValue(testAuth),
        kebutuhanRepositoryProvider.overrideWithValue(
          InMemoryKebutuhanRepository(),
        ),
        daftarKebutuhanProvider.overrideWithValue(
          AsyncError<List<KebutuhanWarga>>(
            Exception('Simulasi kegagalan pengambilan data'),
            StackTrace.empty,
          ),
        ),
      ],
    );
  }

  testWidgets('M12: Beranda menampilkan Error State kebutuhan terakhir', (
    tester,
  ) async {
    final container = buatContainerError();

    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const IpsGuideApp(),
      ),
    );

    await tunggu(tester, find.text('Mulai Panduan'));

    await tunggu(tester, find.text('Gagal memuat kebutuhan'));

    await tester.ensureVisible(find.text('Gagal memuat kebutuhan'));

    await tenang(tester);

    expect(find.text('Kebutuhan Terakhir'), findsOneWidget);

    expect(find.text('Gagal memuat kebutuhan'), findsOneWidget);

    expect(
      find.text('Periksa koneksi internet dan coba kembali.'),
      findsOneWidget,
    );

    expect(find.byTooltip('Coba lagi'), findsOneWidget);

    expect(find.text('Belum ada kebutuhan'), findsNothing);

    expect(tester.takeException(), isNull);
  });

  testWidgets('M12-M14: Riwayat menampilkan Error State daftar kebutuhan', (
    tester,
  ) async {
    final container = buatContainerError();

    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const IpsGuideApp(),
      ),
    );

    await tunggu(tester, find.text('Mulai Panduan'));

    container.read(routerProvider).go('/riwayat');

    await tunggu(tester, find.text('Riwayat Kebutuhan'));

    await tunggu(tester, find.text('Daftar gagal dimuat.'));

    expect(find.text('Daftar kebutuhan terkirim'), findsOneWidget);

    expect(find.text('Daftar gagal dimuat.'), findsOneWidget);

    expect(
      find.text('Periksa koneksi internet dan coba kembali.'),
      findsOneWidget,
    );

    expect(find.byKey(const Key('riwayat-coba-lagi')), findsOneWidget);

    expect(find.text('Coba Lagi'), findsOneWidget);

    expect(
      find.textContaining('Simulasi kegagalan pengambilan data'),
      findsNothing,
    );

    expect(find.text('Belum ada kebutuhan yang dikirim.'), findsNothing);

    expect(find.text('Sampaikan Kebutuhan Baru'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}

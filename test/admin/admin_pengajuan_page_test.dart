import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ips_guide/domain/entities/kebutuhan_warga.dart';
import 'package:ips_guide/features/admin/application/admin_providers.dart';
import 'package:ips_guide/features/admin/presentation/admin_pengajuan_page.dart';

KebutuhanWarga buatPengajuan({
  required String id,
  String status = KebutuhanWarga.statusMenunggu,
  String? catatan,
}) {
  return KebutuhanWarga(
    id: id,
    pemilikUid: 'warga-001',
    namaPemohon: 'Warga $id',
    serviceId: 'ktp',
    serviceNama: 'KTP',
    pesan: 'Pengajuan pelayanan administrasi kependudukan.',
    dibuatPada: DateTime(2026, 12, 21),
    status: status,
    catatanAdmin: catatan,
  );
}

Future<void> bukaHalaman(
  WidgetTester tester,
  List<KebutuhanWarga> daftar,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        adminDaftarKebutuhanProvider.overrideWithValue(
          AsyncData<List<KebutuhanWarga>>(daftar),
        ),
      ],
      child: const MaterialApp(home: AdminPengajuanPage()),
    ),
  );

  await tester.pumpAndSettle();
}

Future<void> tekanTombol(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  group('Pengajuan Admin Minggu 15', () {
    testWidgets('Pengajuan Menunggu memiliki tombol Setujui dan Tolak', (
      tester,
    ) async {
      await bukaHalaman(tester, [buatPengajuan(id: '1')]);

      expect(find.byKey(const Key('setujui-1')), findsOneWidget);

      expect(find.byKey(const Key('tolak-1')), findsOneWidget);
    });

    testWidgets('Tombol Setujui membuka dialog dengan catatan opsional', (
      tester,
    ) async {
      await bukaHalaman(tester, [buatPengajuan(id: '1')]);

      await tekanTombol(tester, find.byKey(const Key('setujui-1')));

      expect(find.text('Setujui Pengajuan'), findsOneWidget);

      expect(find.text('Catatan Admin (opsional)'), findsOneWidget);

      expect(find.byKey(const Key('admin-catatan')), findsOneWidget);
    });

    testWidgets('Penolakan tanpa alasan tidak dapat dikonfirmasi', (
      tester,
    ) async {
      await bukaHalaman(tester, [buatPengajuan(id: '1')]);

      await tekanTombol(tester, find.byKey(const Key('tolak-1')));

      await tekanTombol(
        tester,
        find.byKey(const Key('admin-konfirmasi-keputusan')),
      );

      expect(find.text('Alasan minimal 5 karakter.'), findsOneWidget);

      expect(find.text('Tolak Pengajuan'), findsOneWidget);
    });

    testWidgets('Alasan penolakan kurang dari lima karakter ditolak', (
      tester,
    ) async {
      await bukaHalaman(tester, [buatPengajuan(id: '1')]);

      await tekanTombol(tester, find.byKey(const Key('tolak-1')));

      await tester.enterText(find.byKey(const Key('admin-catatan')), 'abc');

      await tekanTombol(
        tester,
        find.byKey(const Key('admin-konfirmasi-keputusan')),
      );

      expect(find.text('Alasan minimal 5 karakter.'), findsOneWidget);
    });

    testWidgets('Alasan berupa spasi tidak dianggap valid', (tester) async {
      await bukaHalaman(tester, [buatPengajuan(id: '1')]);

      await tekanTombol(tester, find.byKey(const Key('tolak-1')));

      await tester.enterText(find.byKey(const Key('admin-catatan')), '      ');

      await tekanTombol(
        tester,
        find.byKey(const Key('admin-konfirmasi-keputusan')),
      );

      expect(find.text('Alasan minimal 5 karakter.'), findsOneWidget);
    });

    testWidgets('Tombol Batal menutup dialog tanpa memproses pengajuan', (
      tester,
    ) async {
      await bukaHalaman(tester, [buatPengajuan(id: '1')]);

      await tekanTombol(tester, find.byKey(const Key('tolak-1')));

      await tekanTombol(tester, find.text('Batal'));

      expect(find.text('Tolak Pengajuan'), findsNothing);

      expect(find.byKey(const Key('tolak-1')), findsOneWidget);

      expect(find.byKey(const Key('setujui-1')), findsOneWidget);
    });

    testWidgets(
      'Pengajuan Disetujui menampilkan catatan tanpa tombol keputusan',
      (tester) async {
        await bukaHalaman(tester, [
          buatPengajuan(
            id: '1',
            status: KebutuhanWarga.statusDisetujui,
            catatan: 'Silakan datang ke kantor kelurahan.',
          ),
        ]);

        expect(find.text('Catatan Admin:'), findsOneWidget);

        expect(
          find.text('Silakan datang ke kantor kelurahan.'),
          findsOneWidget,
        );

        expect(find.byKey(const Key('setujui-1')), findsNothing);

        expect(find.byKey(const Key('tolak-1')), findsNothing);
      },
    );

    testWidgets('Pengajuan Ditolak menampilkan alasan tanpa tombol keputusan', (
      tester,
    ) async {
      await bukaHalaman(tester, [
        buatPengajuan(
          id: '1',
          status: KebutuhanWarga.statusDitolak,
          catatan: 'Persyaratan belum lengkap.',
        ),
      ]);

      expect(find.text('Persyaratan belum lengkap.'), findsOneWidget);

      expect(find.byKey(const Key('setujui-1')), findsNothing);

      expect(find.byKey(const Key('tolak-1')), findsNothing);
    });

    testWidgets('Filter Ditolak hanya menampilkan pengajuan ditolak', (
      tester,
    ) async {
      await bukaHalaman(tester, [
        buatPengajuan(id: '1'),
        buatPengajuan(id: '2', status: KebutuhanWarga.statusDisetujui),
        buatPengajuan(id: '3', status: KebutuhanWarga.statusDitolak),
      ]);

      final filter = find.widgetWithText(ChoiceChip, 'Ditolak');

      await tekanTombol(tester, filter);

      expect(find.byKey(const Key('admin-pengajuan-1')), findsNothing);

      expect(find.byKey(const Key('admin-pengajuan-2')), findsNothing);

      expect(find.byKey(const Key('admin-pengajuan-3')), findsOneWidget);

      expect(find.text('Menampilkan 1 dari 3 pengajuan.'), findsOneWidget);
    });

    testWidgets('Daftar kosong menampilkan pesan tidak ada pengajuan', (
      tester,
    ) async {
      await bukaHalaman(tester, []);

      expect(find.text('Tidak ada pengajuan.'), findsOneWidget);

      expect(find.text('Menampilkan 0 dari 0 pengajuan.'), findsOneWidget);
    });
  });
}

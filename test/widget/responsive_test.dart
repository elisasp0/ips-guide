
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ips_guide/app/app.dart';

import '../support/widget_utils.dart';

/// Uji responsif IPS Guide — Minggu 12.
/// Ukuran layar: 360 / 768 / 1280 px.
///
/// Memastikan navigasi adaptif, batas lebar konten 900 px,
/// dan alur panduan berjalan tanpa overflow.
void main() {
  setUpAll(siapkanRepository);

  Future<void> aturLayar(
    WidgetTester tester,
    Size ukuran,
  ) async {
    tester.view.physicalSize = ukuran;
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.reset);
  }

  /// Memastikan widget terlihat sebelum ditekan.
  Future<void> ketuk(
    WidgetTester tester,
    Finder finder,
  ) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pump();
  }

  testWidgets(
    '360 px: NavigationBar, alur sampai H4 tanpa overflow',
    (tester) async {
      await aturLayar(tester, const Size(360, 800));

      await tester.pumpWidget(
        bungkusAplikasi(const IpsGuideApp()),
      );

      await tunggu(tester, find.text('Mulai Panduan'));

      // Mobile menggunakan NavigationBar.
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      // Menu Riwayat tersedia pada navigasi mobile.
      expect(find.text('Riwayat'), findsOneWidget);

      await ketuk(tester, find.text('Mulai Panduan'));

      await tunggu(tester, find.text('Pilih Layanan'));

      await ketuk(tester, find.text('Kartu Keluarga'));

      await tunggu(
        tester,
        find.text('Bagaimana kondisi Kartu Keluarga Anda?'),
      );
    },
  );

  testWidgets(
    '768 px: NavigationRail menggantikan NavigationBar',
    (tester) async {
      await aturLayar(tester, const Size(768, 1024));

      await tester.pumpWidget(
        bungkusAplikasi(const IpsGuideApp()),
      );

      await tunggu(tester, find.text('Mulai Panduan'));

      // Tablet menggunakan NavigationRail.
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      // Menu Riwayat tersedia pada NavigationRail.
      expect(find.text('Riwayat'), findsOneWidget);

      // Navigasi lewat rail tetap berfungsi.
      await ketuk(tester, find.text('Layanan'));

      await tunggu(tester, find.text('Pilih Layanan'));

      expect(
        find.text('Kartu Tanda Penduduk Elektronik'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    '1280 px: lebar isi maksimal 900 px, tanpa overflow',
    (tester) async {
      await aturLayar(tester, const Size(1280, 900));

      await tester.pumpWidget(
        bungkusAplikasi(const IpsGuideApp()),
      );

      await tunggu(tester, find.text('Mulai Panduan'));

      // Desktop menggunakan NavigationRail.
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      // Minggu 12: batas maksimal lebar konten adalah 900 px.
      final kartu = find.byType(Card);

      expect(kartu, findsWidgets);

      for (final element in kartu.evaluate()) {
        final lebarKartu = tester.getSize(
          find.byWidget(element.widget),
        ).width;

        expect(
          lebarKartu,
          lessThanOrEqualTo(900),
        );
      }

      await ketuk(tester, find.text('Mulai Panduan'));

      await tunggu(tester, find.text('Pilih Layanan'));

      await ketuk(
        tester,
        find.text('Surat Keterangan Domisili'),
      );

      await tunggu(
        tester,
        find.text('Untuk keperluan apa surat domisili ini?'),
      );
    },
  );
}

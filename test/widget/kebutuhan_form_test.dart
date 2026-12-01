
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ips_guide/app/app.dart';

import '../support/widget_utils.dart';

/// Uji Sampaikan Kebutuhan dan Riwayat — Minggu 12.
///
/// Memastikan struktur formulir, validasi input, empty state,
/// penyimpanan data, dan navigasi otomatis ke halaman Riwayat.
void main() {
  setUpAll(siapkanRepository);

  /// Memastikan widget terlihat sebelum ditekan.
  Future<void> ketuk(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pump();
  }

  Future<void> bukaForm(WidgetTester tester) async {
    await tester.pumpWidget(
      bungkusAplikasi(const IpsGuideApp()),
    );

    await tunggu(tester, find.text('Mulai Panduan'));

    final pintu = find.byKey(
      const Key('h2-sampaikan-kebutuhan'),
    );

    await ketuk(tester, pintu);

    await tunggu(
      tester,
      find.byKey(const Key('h7-nama')),
    );
  }

  Future<void> isiNama(
    WidgetTester tester,
    String nilai,
  ) async {
    await tester.enterText(
      find.byKey(const Key('h7-nama')),
      nilai,
    );

    await tenang(tester, frames: 2);
  }

  Future<void> isiPesan(
    WidgetTester tester,
    String nilai,
  ) async {
    await tester.enterText(
      find.byKey(const Key('h7-pesan')),
      nilai,
    );

    await tenang(tester, frames: 2);
  }

  Future<void> pilihLayanan(
    WidgetTester tester,
    String label,
  ) async {
    await ketuk(
      tester,
      find.byKey(const Key('h7-layanan')),
    );

    await tenang(tester);

    await ketuk(tester, find.text(label).last);

    await tenang(tester);
  }

  Future<void> tekanKirim(WidgetTester tester) async {
    await ketuk(
      tester,
      find.byKey(const Key('h7-kirim')),
    );

    await tenang(tester);
  }

  /// Memeriksa bahwa tidak ada data yang tersimpan.
  ///
  /// Minggu 12: daftar kebutuhan berada di halaman Riwayat,
  /// bukan lagi di halaman formulir.
  Future<void> pastikanRiwayatKosong(
    WidgetTester tester,
  ) async {
    await ketuk(tester, find.text('Riwayat').last);

    await tunggu(
      tester,
      find.text('Riwayat Kebutuhan'),
    );

    await tunggu(
      tester,
      find.text('Belum ada kebutuhan yang dikirim.'),
    );

    expect(
      find.text('Belum ada kebutuhan yang dikirim.'),
      findsOneWidget,
    );
  }

  /// Memastikan pengiriman tidak valid tetap berada di formulir.
  void pastikanTetapDiForm() {
    expect(
      find.byKey(const Key('h7-nama')),
      findsOneWidget,
    );

    expect(
      find.byKey(const Key('h7-kirim')),
      findsOneWidget,
    );
  }

  testWidgets(
    'H7 punya tiga kolom dan halaman Riwayat masih kosong',
    (tester) async {
      await bukaForm(tester);

      expect(
        find.byKey(const Key('h7-nama')),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('h7-layanan')),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('h7-pesan')),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('h7-kirim')),
        findsOneWidget,
      );

      // Daftar tidak lagi berada di halaman formulir.
      expect(
        find.text('Belum ada kebutuhan yang dikirim.'),
        findsNothing,
      );

      await pastikanRiwayatKosong(tester);
    },
  );

  testWidgets(
    'Kirim tanpa isi → tiga pesan galat + SnackBar gagal',
    (tester) async {
      await bukaForm(tester);
      await tekanKirim(tester);

      expect(
        find.text('Nama pemohon wajib diisi.'),
        findsOneWidget,
      );

      expect(
        find.text('Pilih jenis layanan.'),
        findsOneWidget,
      );

      expect(
        find.text('Pesan atau kebutuhan wajib diisi.'),
        findsOneWidget,
      );

      expect(
        find.text('Periksa kembali isian yang ditandai merah.'),
        findsOneWidget,
      );

      pastikanTetapDiForm();

      await pastikanRiwayatKosong(tester);
    },
  );

  testWidgets(
    'Nama kurang dari tiga karakter ditolak',
    (tester) async {
      await bukaForm(tester);

      await isiNama(tester, 'Bu');
      await tekanKirim(tester);

      expect(
        find.text('Nama minimal 3 karakter.'),
        findsOneWidget,
      );

      pastikanTetapDiForm();

      await pastikanRiwayatKosong(tester);
    },
  );

  testWidgets(
    'Nama yang mengandung angka ditolak',
    (tester) async {
      await bukaForm(tester);

      await isiNama(tester, 'Budi 123');
      await tekanKirim(tester);

      expect(
        find.text('Nama tidak boleh mengandung angka.'),
        findsOneWidget,
      );

      pastikanTetapDiForm();

      await pastikanRiwayatKosong(tester);
    },
  );

  testWidgets(
    'Nama lebih dari enam puluh karakter ditolak',
    (tester) async {
      await bukaForm(tester);

      final namaPanjang = List.filled(61, 'a').join();

      expect(namaPanjang.length, 61);

      await isiNama(tester, namaPanjang);
      await tekanKirim(tester);

      expect(
        find.text('Nama maksimal 60 karakter.'),
        findsOneWidget,
      );

      pastikanTetapDiForm();

      await pastikanRiwayatKosong(tester);
    },
  );

  testWidgets(
    'Pesan kosong ditolak meski nama dan layanan valid',
    (tester) async {
      await bukaForm(tester);

      await isiNama(tester, 'Budi Santoso');
      await pilihLayanan(tester, 'Kartu Keluarga');

      await tekanKirim(tester);

      expect(
        find.text('Pesan atau kebutuhan wajib diisi.'),
        findsOneWidget,
      );

      expect(
        find.text('Nama pemohon wajib diisi.'),
        findsNothing,
      );

      expect(
        find.text('Pilih jenis layanan.'),
        findsNothing,
      );

      pastikanTetapDiForm();

      await pastikanRiwayatKosong(tester);
    },
  );

  testWidgets(
    'Pesan kurang dari sepuluh karakter ditolak',
    (tester) async {
      await bukaForm(tester);

      await isiNama(tester, 'Budi Santoso');
      await isiPesan(tester, 'Tolong');

      await tekanKirim(tester);

      expect(
        find.text('Pesan minimal 10 karakter.'),
        findsOneWidget,
      );

      pastikanTetapDiForm();

      await pastikanRiwayatKosong(tester);
    },
  );

  testWidgets(
    'Layanan belum dipilih ditolak meski kolom lain valid',
    (tester) async {
      await bukaForm(tester);

      await isiNama(tester, 'Budi Santoso');

      await isiPesan(
        tester,
        'Perlu menambah anggota keluarga baru.',
      );

      await tekanKirim(tester);

      expect(
        find.text('Pilih jenis layanan.'),
        findsOneWidget,
      );

      pastikanTetapDiForm();

      await pastikanRiwayatKosong(tester);
    },
  );

  testWidgets(
    'Data valid tersimpan, SnackBar sukses tampil, '
    'dan otomatis menuju Riwayat',
    (tester) async {
      await bukaForm(tester);

      await isiNama(tester, 'Budi Santoso');

      await pilihLayanan(tester, 'Kartu Keluarga');

      await isiPesan(
        tester,
        'Perlu menambah anggota keluarga baru.',
      );

      await tekanKirim(tester);

      // Pesan berhasil.
      await tunggu(
        tester,
        find.text(
          'Kebutuhan terkirim. Petugas akan menindaklanjuti.',
        ),
      );

      // Minggu 12: otomatis berpindah ke Riwayat.
      await tunggu(
        tester,
        find.text('Riwayat Kebutuhan'),
      );

      // Data yang baru dikirim tampil di Riwayat.
      await tunggu(
        tester,
        find.text('Budi Santoso'),
      );

      expect(
        find.text('Perlu menambah anggota keluarga baru.'),
        findsOneWidget,
      );

      expect(
        find.text('Belum ada kebutuhan yang dikirim.'),
        findsNothing,
      );

      expect(
        find.text('Budi Santoso'),
        findsOneWidget,
      );

      expect(
        find.text('Nama pemohon wajib diisi.'),
        findsNothing,
      );

      // Formulir tidak lagi ditampilkan setelah navigasi.
      expect(
        find.byKey(const Key('h7-nama')),
        findsNothing,
      );

      expect(
        find.byKey(const Key('h7-kirim')),
        findsNothing,
      );
    },
  );
}

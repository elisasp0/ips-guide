import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ips_guide/app/app.dart';
import 'package:ips_guide/data/providers.dart';
import 'package:ips_guide/data/repositories/kebutuhan_repository.dart';
import 'package:ips_guide/domain/entities/kebutuhan_warga.dart';

import '../support/widget_utils.dart';

/// Repository khusus untuk simulasi kegagalan koneksi.
class RepositoryGagal implements KebutuhanRepository {
  int jumlahPantau = 0;

  @override
  Stream<List<KebutuhanWarga>> pantau() {
    jumlahPantau++;

    return Stream<List<KebutuhanWarga>>.error(
      Exception('Simulasi koneksi Firestore terputus'),
    );
  }

  @override
  Future<List<KebutuhanWarga>> daftar() async {
    return [];
  }

  @override
  Future<KebutuhanWarga> kirim({
    required String namaPemohon,
    required String serviceId,
    required String serviceNama,
    required String pesan,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<KebutuhanWarga> ubah({
    required String id,
    required String namaPemohon,
    required String serviceId,
    required String serviceNama,
    required String pesan,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> hapus({required String id}) {
    throw UnimplementedError();
  }
}

void main() {
  setUpAll(siapkanRepository);

  testWidgets('Riwayat menampilkan error dan tombol Coba Lagi', (tester) async {
    final repository = RepositoryGagal();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(AsyncData(testRepository)),
          authRepositoryProvider.overrideWithValue(testAuth),
          kebutuhanRepositoryProvider.overrideWithValue(repository),
        ],
        child: const IpsGuideApp(),
      ),
    );

    // Membuka aplikasi.
    await tunggu(tester, find.text('Mulai Panduan'));

    // Membuka menu Riwayat.
    final menuRiwayat = find.text('Riwayat').last;

    await tester.ensureVisible(menuRiwayat);
    await tenang(tester);
    await tester.tap(menuRiwayat);

    // Memastikan halaman Riwayat terbuka.
    await tunggu(tester, find.text('Riwayat Kebutuhan'));

    // Memastikan repository simulasi dipanggil.
    expect(repository.jumlahPantau, greaterThan(0));

    // Menunggu tampilan error.
    await tunggu(tester, find.byKey(const Key('riwayat-coba-lagi')));

    // Memastikan pesan error terlihat.
    expect(find.text('Daftar gagal dimuat.'), findsOneWidget);

    // Memastikan tombol retry terlihat.
    expect(find.text('Coba Lagi'), findsOneWidget);

    // Mencatat jumlah pemanggilan stream.
    final jumlahSebelum = repository.jumlahPantau;

    // Menekan tombol Coba Lagi.
    final tombolRetry = find.byKey(const Key('riwayat-coba-lagi'));

    await tester.ensureVisible(tombolRetry);
    await tester.tap(tombolRetry);

    await tenang(tester);

    // Memastikan stream dipanggil ulang.
    expect(repository.jumlahPantau, greaterThan(jumlahSebelum));
  });
}

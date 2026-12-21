import 'package:flutter_test/flutter_test.dart';
import 'package:ips_guide/domain/entities/kebutuhan_warga.dart';
import 'package:ips_guide/features/admin/application/admin_dashboard_metrics.dart';

KebutuhanWarga buatPengajuan({
  required String id,
  String serviceId = 'ktp',
  String serviceNama = 'KTP',
  String status = KebutuhanWarga.statusMenunggu,
}) {
  return KebutuhanWarga(
    id: id,
    pemilikUid: 'warga-001',
    namaPemohon: 'Warga Tegalsari',
    serviceId: serviceId,
    serviceNama: serviceNama,
    pesan: 'Pengajuan kebutuhan pelayanan warga.',
    dibuatPada: DateTime(2026, 12, 21),
    status: status,
  );
}

void main() {
  group('Dashboard Admin Minggu 15', () {
    test('Dashboard kosong menghasilkan seluruh KPI nol', () {
      final hasil = AdminDashboardMetrics.hitung([]);

      expect(hasil.totalPengajuan, 0);
      expect(hasil.jumlahMenunggu, 0);
      expect(hasil.jumlahDisetujui, 0);
      expect(hasil.jumlahDitolak, 0);
      expect(hasil.jumlahDiproses, 0);
      expect(hasil.tingkatPersetujuan, 0);
      expect(hasil.tingkatPenyelesaian, 0);
      expect(hasil.statistikLayanan, isEmpty);
    });

    test('Seluruh pengajuan berstatus Menunggu', () {
      final hasil = AdminDashboardMetrics.hitung([
        buatPengajuan(id: '1'),
        buatPengajuan(id: '2'),
        buatPengajuan(id: '3'),
      ]);

      expect(hasil.totalPengajuan, 3);
      expect(hasil.jumlahMenunggu, 3);
      expect(hasil.jumlahDisetujui, 0);
      expect(hasil.jumlahDitolak, 0);
      expect(hasil.jumlahDiproses, 0);
      expect(hasil.tingkatPersetujuan, 0);
      expect(hasil.tingkatPenyelesaian, 0);
    });

    test('KPI sesuai skenario Dashboard dengan sembilan pengajuan', () {
      final hasil = AdminDashboardMetrics.hitung([
        for (int i = 1; i <= 5; i++) buatPengajuan(id: '$i'),
        buatPengajuan(id: '6', serviceId: 'kk', serviceNama: 'KK'),
        buatPengajuan(
          id: '7',
          serviceId: 'kk',
          serviceNama: 'KK',
          status: KebutuhanWarga.statusDisetujui,
        ),
        buatPengajuan(
          id: '8',
          serviceId: 'kk',
          serviceNama: 'KK',
          status: KebutuhanWarga.statusDisetujui,
        ),
        buatPengajuan(
          id: '9',
          serviceId: 'kk',
          serviceNama: 'KK',
          status: KebutuhanWarga.statusDitolak,
        ),
      ]);

      expect(hasil.totalPengajuan, 9);
      expect(hasil.jumlahMenunggu, 6);
      expect(hasil.jumlahDisetujui, 2);
      expect(hasil.jumlahDitolak, 1);
      expect(hasil.jumlahDiproses, 3);

      expect(hasil.tingkatPersetujuan, closeTo(66.6667, 0.001));

      expect(hasil.tingkatPenyelesaian, closeTo(33.3333, 0.001));

      expect(hasil.statistikLayanan.length, 2);
      expect(hasil.statistikLayanan.first.serviceId, 'ktp');
      expect(hasil.statistikLayanan.first.jumlah, 5);
      expect(hasil.statistikLayanan.last.serviceId, 'kk');
      expect(hasil.statistikLayanan.last.jumlah, 4);
    });

    test('Seluruh pengajuan disetujui menghasilkan KPI 100 persen', () {
      final hasil = AdminDashboardMetrics.hitung([
        buatPengajuan(id: '1', status: KebutuhanWarga.statusDisetujui),
        buatPengajuan(id: '2', status: KebutuhanWarga.statusDisetujui),
      ]);

      expect(hasil.jumlahDisetujui, 2);
      expect(hasil.jumlahDiproses, 2);
      expect(hasil.tingkatPersetujuan, 100);
      expect(hasil.tingkatPenyelesaian, 100);
    });

    test('Seluruh pengajuan ditolak tetap dihitung selesai', () {
      final hasil = AdminDashboardMetrics.hitung([
        buatPengajuan(id: '1', status: KebutuhanWarga.statusDitolak),
        buatPengajuan(id: '2', status: KebutuhanWarga.statusDitolak),
      ]);

      expect(hasil.jumlahDitolak, 2);
      expect(hasil.jumlahDiproses, 2);
      expect(hasil.tingkatPersetujuan, 0);
      expect(hasil.tingkatPenyelesaian, 100);
    });

    test('Statistik diurutkan berdasarkan jumlah pengajuan', () {
      final hasil = AdminDashboardMetrics.hitung([
        buatPengajuan(id: '1'),
        buatPengajuan(id: '2', serviceId: 'kk', serviceNama: 'KK'),
        buatPengajuan(id: '3', serviceId: 'kk', serviceNama: 'KK'),
        buatPengajuan(id: '4', serviceId: 'domisili', serviceNama: 'Domisili'),
      ]);

      expect(hasil.statistikLayanan.map((s) => s.serviceId).toList(), [
        'kk',
        'domisili',
        'ktp',
      ]);

      expect(hasil.statistikLayanan.map((s) => s.jumlah).toList(), [2, 1, 1]);
    });

    test('Nama layanan kosong menggunakan ID layanan', () {
      final hasil = AdminDashboardMetrics.hitung([
        buatPengajuan(id: '1', serviceId: 'ktp', serviceNama: ' '),
      ]);

      expect(hasil.statistikLayanan.single.namaLayanan, 'ktp');
    });

    test('Daftar statistik tidak dapat dimodifikasi', () {
      final hasil = AdminDashboardMetrics.hitung([buatPengajuan(id: '1')]);

      expect(() => hasil.statistikLayanan.clear(), throwsUnsupportedError);
    });
  });

  group('Status pengajuan warga Minggu 15', () {
    test('Pengajuan Menunggu masih dapat diubah', () {
      final pengajuan = buatPengajuan(id: '1');

      expect(pengajuan.isMenunggu, isTrue);
      expect(pengajuan.isDisetujui, isFalse);
      expect(pengajuan.isDitolak, isFalse);
      expect(pengajuan.sudahDiproses, isFalse);
      expect(pengajuan.bisaDiubah, isTrue);
    });

    test('Pengajuan Disetujui tidak dapat diubah', () {
      final pengajuan = buatPengajuan(
        id: '2',
        status: KebutuhanWarga.statusDisetujui,
      );

      expect(pengajuan.isMenunggu, isFalse);
      expect(pengajuan.isDisetujui, isTrue);
      expect(pengajuan.isDitolak, isFalse);
      expect(pengajuan.sudahDiproses, isTrue);
      expect(pengajuan.bisaDiubah, isFalse);
    });

    test('Pengajuan Ditolak tidak dapat diubah', () {
      final pengajuan = buatPengajuan(
        id: '3',
        status: KebutuhanWarga.statusDitolak,
      );

      expect(pengajuan.isMenunggu, isFalse);
      expect(pengajuan.isDisetujui, isFalse);
      expect(pengajuan.isDitolak, isTrue);
      expect(pengajuan.sudahDiproses, isTrue);
      expect(pengajuan.bisaDiubah, isFalse);
    });
  });
}

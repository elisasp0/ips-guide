
import 'package:flutter_test/flutter_test.dart';

import 'package:ips_guide/domain/entities/kebutuhan_warga.dart';
import 'package:ips_guide/features/kebutuhan/presentation/kebutuhan_page.dart';

void main() {
  final daftar = [
    KebutuhanWarga(
      id: '1',
      pemilikUid: 'user1',
      namaPemohon: 'Andi',
      serviceId: 'S01',
      serviceNama: 'KTP Baru',
      pesan: 'Saya ingin membuat KTP baru',
      dibuatPada: DateTime(2026, 12, 1, 10, 30),
      status: 'Menunggu',
    ),
    KebutuhanWarga(
      id: '2',
      pemilikUid: 'user2',
      namaPemohon: 'Budi',
      serviceId: 'S02',
      serviceNama: 'Kartu Keluarga',
      pesan: 'Saya ingin memperbarui kartu keluarga',
      dibuatPada: DateTime(2026, 12, 2, 14, 0),
      status: 'Diproses',
    ),
    KebutuhanWarga(
      id: '3',
      pemilikUid: 'user3',
      namaPemohon: 'Citra',
      serviceId: 'S03',
      serviceNama: 'Akta Kelahiran',
      pesan: 'Pengajuan akta kelahiran anak',
      dibuatPada: DateTime(2026, 12, 3, 9, 0),
      status: 'Menunggu',
    ),
  ];

  group('Pengujian pencarian kebutuhan', () {
    test('Mencari berdasarkan nama pemohon', () {
      final hasil = saringKebutuhan(daftar, kataKunci: 'andi');

      expect(hasil.length, 1);
      expect(hasil.first.namaPemohon, 'Andi');
    });

    test('Mencari berdasarkan nama layanan', () {
      final hasil = saringKebutuhan(
        daftar,
        kataKunci: 'Kartu Keluarga',
      );

      expect(hasil.length, 1);
      expect(hasil.first.serviceId, 'S02');
    });

    test('Mencari berdasarkan isi pesan', () {
      final hasil = saringKebutuhan(
        daftar,
        kataKunci: 'akta kelahiran',
      );

      expect(hasil.length, 1);
      expect(hasil.first.namaPemohon, 'Citra');
    });

    test('Mencari berdasarkan tanggal', () {
      final hasil = saringKebutuhan(
        daftar,
        kataKunci: '02/12/2026',
      );

      expect(hasil.length, 1);
      expect(hasil.first.namaPemohon, 'Budi');
    });

    test('Pencarian tidak membedakan huruf besar dan kecil', () {
      final hasil = saringKebutuhan(
        daftar,
        kataKunci: 'ANDI',
      );

      expect(hasil.length, 1);
    });

    test('Pencarian tanpa hasil menghasilkan daftar kosong', () {
      final hasil = saringKebutuhan(
        daftar,
        kataKunci: 'tidak ditemukan',
      );

      expect(hasil, isEmpty);
    });

    test('Kata kunci kosong menampilkan seluruh data', () {
      final hasil = saringKebutuhan(daftar);

      expect(hasil.length, 3);
    });
  });

  group('Pengujian filter status', () {
    test('Filter Menunggu hanya menampilkan status Menunggu', () {
      final hasil = saringKebutuhan(
        daftar,
        status: 'Menunggu',
      );

      expect(hasil.length, 2);
      expect(
        hasil.every((k) => k.status == 'Menunggu'),
        isTrue,
      );
    });

    test('Filter Diproses hanya menampilkan status Diproses', () {
      final hasil = saringKebutuhan(
        daftar,
        status: 'Diproses',
      );

      expect(hasil.length, 1);
      expect(hasil.first.namaPemohon, 'Budi');
    });

    test('Filter Semua menampilkan seluruh data', () {
      final hasil = saringKebutuhan(
        daftar,
        status: 'Semua',
      );

      expect(hasil.length, 3);
    });

    test('Pencarian dan filter status dapat digunakan bersama', () {
      final hasil = saringKebutuhan(
        daftar,
        kataKunci: 'akta',
        status: 'Menunggu',
      );

      expect(hasil.length, 1);
      expect(hasil.first.namaPemohon, 'Citra');
    });
  });

  group('Pengujian ringkasan status', () {
    test('Menghitung jumlah setiap status', () {
      final hasil = hitungStatusKebutuhan(daftar);

      expect(hasil['Menunggu'], 2);
      expect(hasil['Diproses'], 1);
    });

    test('Menghitung status kosong sebagai Menunggu', () {
      final data = [
        KebutuhanWarga(
          id: '4',
          pemilikUid: 'user4',
          namaPemohon: 'Dina',
          serviceId: 'S04',
          serviceNama: 'Surat Domisili',
          pesan: 'Saya membutuhkan surat domisili',
          dibuatPada: DateTime(2026, 12, 4),
          status: '',
        ),
      ];

      final hasil = hitungStatusKebutuhan(data);

      expect(hasil['Menunggu'], 1);
    });

    test('Daftar kosong menghasilkan ringkasan kosong', () {
      final hasil = hitungStatusKebutuhan([]);

      expect(hasil, isEmpty);
    });
  });
}

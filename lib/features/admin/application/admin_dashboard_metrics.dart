import '../../../domain/entities/kebutuhan_warga.dart';

/// Statistik jumlah pengajuan berdasarkan jenis layanan.
class StatistikLayanan {
  final String serviceId;
  final String namaLayanan;
  final int jumlah;

  const StatistikLayanan({
    required this.serviceId,
    required this.namaLayanan,
    required this.jumlah,
  });
}

/// Hasil perhitungan indikator Dashboard Admin.
class AdminDashboardMetrics {
  final int totalPengajuan;
  final int jumlahMenunggu;
  final int jumlahDisetujui;
  final int jumlahDitolak;
  final List<StatistikLayanan> statistikLayanan;

  const AdminDashboardMetrics({
    required this.totalPengajuan,
    required this.jumlahMenunggu,
    required this.jumlahDisetujui,
    required this.jumlahDitolak,
    required this.statistikLayanan,
  });

  /// Jumlah pengajuan yang telah diproses Admin.
  int get jumlahDiproses => jumlahDisetujui + jumlahDitolak;

  /// Persentase pengajuan yang disetujui.
  double get tingkatPersetujuan {
    if (jumlahDiproses == 0) {
      return 0;
    }

    return jumlahDisetujui / jumlahDiproses * 100;
  }

  /// Persentase seluruh pengajuan yang telah diproses.
  double get tingkatPenyelesaian {
    if (totalPengajuan == 0) {
      return 0;
    }

    return jumlahDiproses / totalPengajuan * 100;
  }

  /// Menghitung seluruh KPI berdasarkan data pengajuan.
  factory AdminDashboardMetrics.hitung(List<KebutuhanWarga> daftar) {
    int menunggu = 0;
    int disetujui = 0;
    int ditolak = 0;

    final jumlahPerLayanan = <String, int>{};
    final namaPerLayanan = <String, String>{};

    for (final kebutuhan in daftar) {
      switch (kebutuhan.status) {
        case KebutuhanWarga.statusMenunggu:
          menunggu++;
          break;

        case KebutuhanWarga.statusDisetujui:
          disetujui++;
          break;

        case KebutuhanWarga.statusDitolak:
          ditolak++;
          break;
      }

      final id = kebutuhan.serviceId;
      final nama = kebutuhan.serviceNama.trim();

      jumlahPerLayanan.update(id, (jumlah) => jumlah + 1, ifAbsent: () => 1);

      namaPerLayanan.putIfAbsent(id, () => nama.isEmpty ? id : nama);
    }

    final statistik = jumlahPerLayanan.entries.map((entry) {
      return StatistikLayanan(
        serviceId: entry.key,
        namaLayanan: namaPerLayanan[entry.key] ?? entry.key,
        jumlah: entry.value,
      );
    }).toList();

    // Urutkan dari layanan dengan pengajuan terbanyak.
    statistik.sort((a, b) {
      final urutan = b.jumlah.compareTo(a.jumlah);

      if (urutan != 0) {
        return urutan;
      }

      return a.namaLayanan.compareTo(b.namaLayanan);
    });

    return AdminDashboardMetrics(
      totalPengajuan: daftar.length,
      jumlahMenunggu: menunggu,
      jumlahDisetujui: disetujui,
      jumlahDitolak: ditolak,
      statistikLayanan: List.unmodifiable(statistik),
    );
  }
}

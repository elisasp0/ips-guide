/// Kebutuhan atau pengajuan yang dikirim oleh warga.
///
/// Mendukung pengiriman, edit, hapus, serta proses
/// persetujuan dan penolakan oleh Admin pada Minggu 15.
class KebutuhanWarga {
  static const String statusMenunggu = 'Menunggu';
  static const String statusDisetujui = 'Disetujui';
  static const String statusDitolak = 'Ditolak';

  final String id;
  final String pemilikUid;
  final String namaPemohon;
  final String serviceId;
  final String serviceNama;
  final String pesan;
  final DateTime dibuatPada;

  /// Status pengajuan kebutuhan warga.
  final String status;

  /// Waktu terakhir kebutuhan diperbarui.
  final DateTime? diubahPada;

  /// Catatan persetujuan atau alasan penolakan Admin.
  final String? catatanAdmin;

  /// Waktu pengajuan diproses oleh Admin.
  final DateTime? diprosesPada;

  /// UID Admin yang memproses pengajuan.
  final String? diprosesOleh;

  const KebutuhanWarga({
    required this.id,
    required this.pemilikUid,
    required this.namaPemohon,
    required this.serviceId,
    required this.serviceNama,
    required this.pesan,
    required this.dibuatPada,
    this.status = statusMenunggu,
    this.diubahPada,
    this.catatanAdmin,
    this.diprosesPada,
    this.diprosesOleh,
  });

  /// Hanya kebutuhan berstatus Menunggu yang dapat
  /// diubah atau dihapus oleh warga.
  bool get bisaDiubah => status == statusMenunggu;

  /// Memeriksa apakah pengajuan masih menunggu.
  bool get isMenunggu => status == statusMenunggu;

  /// Memeriksa apakah pengajuan sudah disetujui.
  bool get isDisetujui => status == statusDisetujui;

  /// Memeriksa apakah pengajuan sudah ditolak.
  bool get isDitolak => status == statusDitolak;

  /// Memeriksa apakah pengajuan sudah diproses.
  bool get sudahDiproses => isDisetujui || isDitolak;
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/kebutuhan_warga.dart';

/// Repository khusus pengelolaan pengajuan oleh Admin.
class AdminKebutuhanRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  AdminKebutuhanRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _kebutuhan =>
      _firestore.collection('kebutuhan_warga');

  /// Memastikan pengguna yang sedang login adalah Admin.
  Future<String> _periksaAdmin() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('Silakan login terlebih dahulu.');
    }

    final profil = await _firestore.collection('users').doc(user.uid).get();

    if (!profil.exists || profil.data()?['role'] != 'admin') {
      throw StateError('Akses hanya diperbolehkan untuk Admin.');
    }

    return user.uid;
  }

  DateTime? _bacaTanggal(dynamic nilai) {
    if (nilai is Timestamp) {
      return nilai.toDate();
    }

    if (nilai is DateTime) {
      return nilai;
    }

    return null;
  }

  /// Mengubah dokumen Firestore menjadi entity KebutuhanWarga.
  KebutuhanWarga _petakan(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final dibuatPada = _bacaTanggal(data['dibuatPada']);

    if (dibuatPada == null) {
      throw StateError('Tanggal pengajuan ${doc.id} tidak valid.');
    }

    return KebutuhanWarga(
      id: doc.id,
      pemilikUid: data['pemilikUid'] as String? ?? '',
      namaPemohon: data['namaPemohon'] as String? ?? '',
      serviceId: data['serviceId'] as String? ?? '',
      serviceNama: data['serviceNama'] as String? ?? '',
      pesan: data['pesan'] as String? ?? '',
      dibuatPada: dibuatPada,
      status: data['status'] as String? ?? KebutuhanWarga.statusMenunggu,
      diubahPada: _bacaTanggal(data['diubahPada']),
      catatanAdmin: data['catatanAdmin'] as String?,
      diprosesPada: _bacaTanggal(data['diprosesPada']),
      diprosesOleh: data['diprosesOleh'] as String?,
    );
  }

  /// Memantau seluruh pengajuan warga secara real-time.
  Stream<List<KebutuhanWarga>> pantauSemua() async* {
    await _periksaAdmin();

    yield* _kebutuhan.snapshots().map((snapshot) {
      final hasil = snapshot.docs.map(_petakan).toList();

      hasil.sort((a, b) => b.dibuatPada.compareTo(a.dibuatPada));

      return hasil;
    });
  }

  /// Menyetujui pengajuan warga.
  Future<void> setujui({required String id, String catatan = ''}) {
    return _proses(
      id: id,
      status: KebutuhanWarga.statusDisetujui,
      catatan: catatan,
    );
  }

  /// Menolak pengajuan warga.
  Future<void> tolak({required String id, required String catatan}) {
    return _proses(
      id: id,
      status: KebutuhanWarga.statusDitolak,
      catatan: catatan,
    );
  }

  /// Memvalidasi dan menyimpan keputusan Admin.
  Future<void> _proses({
    required String id,
    required String status,
    required String catatan,
  }) async {
    final adminUid = await _periksaAdmin();
    final isiCatatan = catatan.trim();

    if (id.trim().isEmpty) {
      throw ArgumentError('ID pengajuan tidak valid.');
    }

    if (status != KebutuhanWarga.statusDisetujui &&
        status != KebutuhanWarga.statusDitolak) {
      throw ArgumentError('Status keputusan tidak valid.');
    }

    if (status == KebutuhanWarga.statusDitolak && isiCatatan.length < 5) {
      throw ArgumentError('Alasan penolakan minimal 5 karakter.');
    }

    if (isiCatatan.length > 300) {
      throw ArgumentError('Catatan Admin maksimal 300 karakter.');
    }

    final doc = _kebutuhan.doc(id);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(doc);

      if (!snapshot.exists) {
        throw StateError('Pengajuan tidak ditemukan.');
      }

      final data = snapshot.data()!;
      final statusLama =
          data['status'] as String? ?? KebutuhanWarga.statusMenunggu;

      if (statusLama != KebutuhanWarga.statusMenunggu) {
        throw StateError('Pengajuan sudah diproses sebelumnya.');
      }

      transaction.update(doc, {
        'status': status,
        'catatanAdmin': isiCatatan,
        'diprosesPada': FieldValue.serverTimestamp(),
        'diprosesOleh': adminUid,
      });
    });
  }
}


# BUG LOG - IPS-Guide
## Pengujian dan Perbaikan Minggu 14

**Nama Proyek:** IPS-Guide
**Platform:** Flutter Web
**Backend:** Firebase Authentication dan Cloud Firestore
**Tanggal Evaluasi Akhir:** 19 Desember 2026

## 1. Tujuan

Dokumentasi bug log dibuat untuk mencatat temuan selama pengujian aplikasi IPS-Guide, tindakan perbaikan, hasil verifikasi, dan keterbatasan aplikasi yang masih perlu dievaluasi.

## 2. Daftar Temuan

| ID | Prioritas | Fitur | Temuan | Status |
|---|---|---|---|---|
| BUG-01 | P2 | Koneksi Internet | Website tidak dapat dimuat ulang ketika browser dalam kondisi Offline. | Open - Keterbatasan aplikasi |
| BUG-02 | P2 | Riwayat Kebutuhan | Tampilan ketika gagal memuat riwayat belum menyediakan tombol Coba Lagi. | Fixed - Lulus widget test |
| BUG-03 | P2 | Mekanisme Retry | Percobaan ulang otomatis provider menyebabkan error state sulit ditampilkan secara stabil dalam pengujian. | Fixed - Lulus widget test |
| BUG-04 | P3 | Pengujian Otomatis | Test lama masih mencari pesan teknis error yang sudah tidak ditampilkan pada halaman Riwayat. | Fixed - Lulus pengujian |

## 3. Detail Temuan dan Perbaikan

### BUG-01 - Kondisi Offline

**Skenario pengujian:**

1. Membuka aplikasi IPS-Guide melalui browser.
2. Mengaktifkan kondisi Offline melalui Developer Tools.
3. Melakukan refresh halaman.
4. Mengembalikan koneksi ke No throttling.
5. Memuat ulang halaman aplikasi.

**Hasil aktual:**

Browser menampilkan ERR_INTERNET_DISCONNECTED ketika halaman dimuat ulang dalam kondisi offline.

Setelah koneksi dipulihkan, website berhasil dibuka kembali.

**Tindak lanjut:**

Kondisi ini dicatat sebagai keterbatasan pemuatan website pada lingkungan pengujian. Dukungan pemuatan ulang secara offline belum diimplementasikan dan diverifikasi.

**Status:** Open.

### BUG-02 - Tombol Coba Lagi pada Riwayat

**Permasalahan:**

Sebelumnya, halaman Riwayat hanya menampilkan pesan ketika data gagal dimuat tanpa menyediakan mekanisme percobaan ulang yang memadai.

**Perbaikan:**

- Menampilkan pesan "Daftar gagal dimuat."
- Menampilkan informasi untuk memeriksa koneksi internet.
- Menambahkan tombol Coba Lagi.
- Menggunakan invalidasi provider untuk mengulangi pengambilan data.

Kode mekanisme retry:

```dart
ref.invalidate(daftarKebutuhanProvider);
```

**Verifikasi:**

Pengujian dilakukan menggunakan file:

test/widget/kebutuhan_retry_test.dart

Hasil pengujian menunjukkan bahwa pesan kesalahan dan tombol Coba Lagi berhasil ditampilkan. Ketika tombol ditekan, repository kembali dipanggil untuk melakukan pengambilan data.

**Status:** Fixed - Lulus widget test.

### BUG-03 - Mekanisme Automatic Retry

**Permasalahan:**

Provider melakukan percobaan ulang secara otomatis ketika terjadi kegagalan pengambilan data. Kondisi tersebut menyebabkan tampilan error state sulit diverifikasi secara stabil dalam pengujian.

**Perbaikan:**

Pengaturan retry pada daftarKebutuhanProvider disesuaikan menggunakan:

```dart
retry: (retryCount, error) => null
```

Pengaturan tersebut menonaktifkan percobaan ulang otomatis pada provider kebutuhan sehingga pengguna dapat melakukan percobaan ulang secara manual melalui tombol Coba Lagi.

**Verifikasi:**

Pengujian error state dan tombol Coba Lagi berhasil dijalankan.

**Status:** Fixed - Lulus widget test.

### BUG-04 - Ketidaksesuaian Pengujian Error State

**Permasalahan:**

Pengujian sebelumnya masih mencari pesan teknis simulasi kegagalan pengambilan data, sedangkan halaman Riwayat telah menggunakan pesan kesalahan yang lebih mudah dipahami pengguna.

**Perbaikan:**

File test/widget/error_state_test.dart diperbarui untuk memeriksa:

- Pesan kesalahan pada halaman Riwayat.
- Informasi pemeriksaan koneksi internet.
- Keberadaan tombol Coba Lagi.
- Tidak ditampilkannya pesan teknis exception.
- Tidak adanya exception pada widget yang diuji.

**Verifikasi:**

Kedua pengujian error state berhasil dijalankan.

```text
00:33 +2: All tests passed!
```

**Status:** Fixed - Lulus pengujian.

## 4. File yang Diperbarui

| File | Keterangan |
|---|---|
| lib/data/providers.dart | Penyesuaian mekanisme retry provider |
| lib/features/kebutuhan/presentation/kebutuhan_page.dart | Perbaikan tampilan error state dan tombol Coba Lagi |
| test/widget/kebutuhan_retry_test.dart | Pengujian mekanisme retry |
| test/widget/error_state_test.dart | Penyesuaian pengujian error state |
| docs/minggu-14/test-case.md | Dokumentasi hasil pengujian |
| docs/minggu-14/bug-log.md | Dokumentasi temuan dan perbaikan |

## 5. Hasil Pengujian Akhir

### Pengujian Manual

| Keterangan | Hasil |
|---|---:|
| Total test case | 15 |
| Berhasil | 14 |
| Gagal | 1 |
| Persentase keberhasilan | 93,33% |

### Pengujian Otomatis

Perintah:

```powershell
flutter test
```

Hasil:

```text
02:15 +177: All tests passed!
```

| Keterangan | Hasil |
|---|---:|
| Total pengujian | 177 |
| Berhasil | 177 |
| Gagal | 0 |
| Persentase keberhasilan | 100% |

### Analisis Statis

Perintah:

```powershell
flutter analyze
```

| Kategori | Jumlah |
|---|---:|
| Error | 0 |
| Warning | 0 |
| Info | 43 |

Temuan kategori info terdiri atas:

- 22 deprecated_member_use.
- 20 avoid_print.
- 1 prefer_initializing_formals.

Temuan tersebut dicatat sebagai rekomendasi pemeliharaan kode berikutnya.

### Pemeriksaan Git

Perintah:

```powershell
git diff --check
```

Hasil: Tidak terdapat keluaran, sehingga tidak ditemukan masalah whitespace pada perubahan yang diperiksa.

## 6. Rekapitulasi Temuan

| Keterangan | Jumlah |
|---|---:|
| Total temuan | 4 |
| Temuan diperbaiki dan diuji | 3 |
| Temuan masih terbuka | 1 |

## 7. Dokumentasi

Bukti pengujian disimpan pada folder:

docs/minggu-14/screenshots/

## 8. Kesimpulan

Pengujian dan perbaikan Minggu 14 dilakukan untuk meningkatkan kualitas, stabilitas, dan penanganan kesalahan pada aplikasi IPS-Guide.

Mekanisme error state dan tombol Coba Lagi telah berhasil diuji menggunakan simulasi kegagalan pengambilan data. Penyesuaian pengujian sebelumnya juga berhasil dilakukan sehingga seluruh 177 pengujian otomatis dinyatakan lulus.

Analisis statis tidak menemukan error maupun warning, tetapi masih terdapat 43 temuan kategori info.

Pemuatan ulang website dalam kondisi offline masih menjadi keterbatasan aplikasi. Pengujian retry yang berhasil tidak membuktikan bahwa website dapat dimuat ulang tanpa koneksi internet maupun bahwa pemulihan koneksi Firestore secara langsung telah berhasil.

Hasil pengujian ini menjadi dasar evaluasi kualitas aplikasi sebelum tahap pengembangan berikutnya.

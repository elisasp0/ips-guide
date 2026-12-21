# Dokumentasi Pengujian IPS-Guide - Minggu 15

## Identitas

- Nama: Elisa Sandita Putri
- NIM: 23.01.55.0010
- Kelas: A1
- Mata Kuliah: Mobile and Web Application Development
- Website: https://ips-guide-2301550010.web.app

## Tujuan Pengujian

Memastikan fitur multi-role, persetujuan dan penolakan pengajuan,
dashboard pelayanan, keamanan akses, serta deployment Firebase
Hosting dapat berjalan sesuai kebutuhan aplikasi.

## Pengujian Manual

| ID | Skenario | Hasil yang Diharapkan | Hasil Aktual | Status |
| --- | --- | --- | --- | --- |
| TC01 | Login warga | Beranda warga tampil | Beranda berhasil tampil | PASS |
| TC02 | Login admin | Panel administrasi dapat diakses | Panel berhasil dibuka | PASS |
| TC03 | Daftar pengajuan admin | Seluruh pengajuan tampil | Data Firestore berhasil ditampilkan | PASS |
| TC04 | Persetujuan pengajuan | Status berubah menjadi Disetujui | Status berhasil diperbarui | PASS |
| TC05 | Validasi alasan penolakan | Alasan kurang dari 5 karakter ditolak | Validasi berjalan | PASS |
| TC06 | Penolakan pengajuan | Status berubah menjadi Ditolak | Status berhasil diperbarui | PASS |
| TC07 | Riwayat persetujuan warga | Status dan catatan admin tampil | Informasi berhasil ditampilkan | PASS |
| TC08 | Riwayat penolakan warga | Alasan penolakan tampil | Alasan berhasil ditampilkan | PASS |
| TC09 | Akses admin oleh warga | Warga dialihkan ke beranda | Akses admin berhasil dibatasi | PASS |
| TC10 | Dashboard KPI | Statistik berdasarkan data Firestore | Statistik berhasil ditampilkan | PASS |
| TC11 | Website publik | Aplikasi dapat dibuka melalui Firebase Hosting | Website berhasil diakses | PASS |
| TC12 | Pencarian riwayat | Data sesuai kata kunci | Pencarian berhasil | PASS |
| TC13 | Filter status Ditolak | Hanya pengajuan ditolak yang tampil | Filter berhasil | PASS |
| TC14 | Pengajuan selesai diproses | Tidak dapat diedit atau dihapus warga | Tombol edit dan hapus tidak tersedia | PASS |
| TC15 | Navigasi admin website publik | Menu Admin tampil dan dapat dibuka | Menu berhasil diakses setelah perbaikan | PASS |

## Ringkasan Pengujian Manual

- Jumlah skenario: 15
- PASS: 15
- FAIL: 0
- Persentase keberhasilan skenario: 100%

## Pengujian Otomatis

| Jenis Pengujian | Jumlah | Lulus | Gagal |
| --- | --- | --- | --- |
| Flutter Test | 198 | 198 | 0 |
| Firestore Rules Test | 20 | 20 | 0 |
| Total | 218 | 218 | 0 |

Pengujian Firestore Rules dilakukan menggunakan Firebase Emulator
untuk memeriksa pembatasan akses, kepemilikan data, perubahan status,
validasi penolakan, dan pencegahan peningkatan role tanpa izin.

## Hasil Dashboard Pelayanan

| Indikator | Hasil |
| --- | --- |
| Total pengajuan | 9 |
| Menunggu | 6 |
| Disetujui | 2 |
| Ditolak | 1 |
| Tingkat persetujuan | 66,7% |
| Tingkat penyelesaian | 33,3% |
| Pengajuan KTP | 5 |
| Pengajuan KK | 4 |

Data merupakan kondisi saat pengujian dan dapat berubah mengikuti
pengajuan yang tersimpan dalam Cloud Firestore.

Statistik layanan menunjukkan jumlah permintaan, bukan persentase
pemanfaatan kapasitas pelayanan.

## Analisis Kode dan Deployment

- Flutter Analyze: 26 temuan kategori info.
- Error: 0.
- Warning: 0.
- Build web release: berhasil.
- Deployment Firebase Hosting: berhasil.
- Deployment Firestore Security Rules: berhasil.

## Bukti Pengujian

| Bukti | Screenshot |
| --- | --- |
| Panel administrasi | [Lihat](screenshots/01-panel-administrasi.png) |
| Dashboard pelayanan | [Lihat](screenshots/02-dashboard-pelayanan.png) |
| Daftar pengajuan | [Lihat](screenshots/03-pengajuan-warga.png) |
| Persetujuan admin | [Lihat](screenshots/04-hasil-persetujuan-admin.png) |
| Validasi penolakan | [Lihat](screenshots/05-validasi-alasan-penolakan.png) |
| Riwayat disetujui | [Lihat](screenshots/06-riwayat-warga-disetujui.png) |
| Riwayat ditolak | [Lihat](screenshots/07-riwayat-warga-ditolak.png) |
| Percobaan akses admin | [Lihat](screenshots/08a-percobaan-akses-admin.png) |
| Hasil pengujian RBAC | [Lihat](screenshots/08b-hasil-pengujian-rbac.png) |
| Dashboard KPI terbaru | [Lihat](screenshots/09-dashboard-kpi-terbaru.png) |
| Flutter Test sebelumnya | [Lihat](screenshots/10-hasil-flutter-test.png) |
| Flutter Test final | [Lihat](screenshots/11-hasil-flutter-test-final.png) |
| Firestore Rules Test | [Lihat](screenshots/13-hasil-pengujian-firestore-rules.png) |
| Build web release | [Lihat](screenshots/14-hasil-build-web-release.png) |
| Deployment Firebase | [Lihat](screenshots/15-hasil-deployment-firebase.png) |
| Login website publik | [Lihat](screenshots/16-halaman-login-website-publik.png) |
| Beranda website publik | [Lihat](screenshots/17-beranda-warga-website-publik.png) |
| Riwayat website publik | [Lihat](screenshots/18-riwayat-warga-website-publik.png) |
| Filter status Ditolak | [Lihat](screenshots/19-filter-ditolak-website-publik.png) |

## Catatan dan Keterbatasan

- Refresh browser ketika perangkat offline masih menjadi keterbatasan
  yang tercatat pada pengujian Minggu 14.
- Flutter Analyze masih menghasilkan 26 informasi.
- Pengujian keamanan menggunakan skenario terpilih pada emulator.
- Pengujian responsif pada website publik terbaru belum dilakukan
  secara khusus.
- Screenshot analyzer dan dashboard publik belum tersedia dalam folder.

## Kesimpulan

Seluruh skenario pengujian manual Minggu 15 yang dilakukan berhasil.
Sebanyak 218 pengujian otomatis juga berhasil tanpa kegagalan.
Aplikasi telah mendukung multi-role, pengelolaan pengajuan,
dashboard pelayanan, pembatasan akses, serta deployment melalui
Firebase Hosting.


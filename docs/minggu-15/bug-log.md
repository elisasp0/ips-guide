# Bug Log IPS-Guide - Minggu 15

## Identitas

- Nama: Elisa Sandita Putri
- NIM: 23.01.55.0010
- Kelas: A1

## Daftar Bug dan Perbaikan

| ID | Permasalahan | Prioritas | Perbaikan | Status |
| --- | --- | --- | --- | --- |
| BUG15-01 | Perubahan tampilan admin menyebabkan pengujian widget lama gagal | P2 | Menyesuaikan pengujian dengan navigasi dan posisi komponen terbaru | FIXED |
| BUG15-02 | Pergantian akun belum memperbarui sesi dan role secara tepat | P1 | Memperbaiki subscription autentikasi dan pembaruan state pengguna | FIXED |
| BUG15-03 | Warna progress bar dashboard sulit dibedakan | P3 | Membedakan warna indikator dan latar progress bar | FIXED |
| BUG15-04 | Menu Admin belum muncul pada navigasi website | P1 | Menambahkan navigasi dinamis berdasarkan role pengguna | FIXED |
| BUG15-05 | Website masih menampilkan tampilan lama setelah deployment | P2 | Melakukan verifikasi versi terbaru melalui browser Incognito | VERIFIED |
| BUG15-06 | Refresh browser ketika offline gagal memuat aplikasi | P2 | Dicatat sebagai keterbatasan lanjutan dari Minggu 14 | OPEN |

## Perapian Kode

Log debugging yang tidak diperlukan telah dihapus dari repository
basis pengetahuan Firestore.

Hasil Flutter Analyze:

- Error: 0
- Warning: 0
- Info: 26

Temuan kategori info masih menjadi pekerjaan perapian berikutnya.

## Verifikasi Perbaikan

- Flutter Test: 198 pengujian lulus.
- Firestore Rules Test: 20 pengujian lulus.
- Build web release: berhasil.
- Deployment Firebase Hosting: berhasil.
- Navigasi Admin website publik: berhasil.
- Pembatasan akses admin oleh warga: berhasil.

## Ringkasan

- Total masalah tercatat: 6.
- FIXED: 4.
- VERIFIED: 1.
- OPEN: 1.

Prioritas merupakan klasifikasi dokumentasi berdasarkan dampak
masalah terhadap penggunaan aplikasi.

Tidak ada masalah P0 atau P1 yang masih terbuka dalam daftar ini.
Keterbatasan refresh offline belum dinyatakan selesai.

## Kesimpulan

Perbaikan Minggu 15 berfokus pada stabilitas autentikasi,
keamanan akses, navigasi multi-role, tampilan dashboard,
dan deployment aplikasi.

Website publik:
https://ips-guide-2301550010.web.app


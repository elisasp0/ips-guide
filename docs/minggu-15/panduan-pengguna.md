# Panduan Pengguna IPS-Guide - Minggu 15

## Identitas Pengembang

- Nama: Elisa Sandita Putri
- NIM: 23.01.55.0010
- Kelas: A1
- Mata Kuliah: Mobile and Web Application Development

## Akses Aplikasi

Website: https://ips-guide-2301550010.web.app

IPS-Guide merupakan aplikasi panduan interaktif layanan
administrasi Kelurahan Tegalsari, Kota Semarang.

Aplikasi menyediakan panduan layanan KTP-el, Kartu Keluarga,
dan Surat Domisili serta pengelolaan pengajuan kebutuhan warga.

## 1. Panduan Pengguna Warga

### Registrasi dan Login

1. Buka website IPS-Guide.
2. Lakukan registrasi apabila belum memiliki akun.
3. Masukkan informasi akun sesuai formulir.
4. Login menggunakan email dan kata sandi.
5. Sistem menampilkan halaman Beranda.

### Menggunakan Panduan Layanan

1. Pilih menu Panduan.
2. Pilih layanan KTP-el, KK, atau Domisili.
3. Jawab pertanyaan sesuai kondisi pemohon.
4. Ikuti pertanyaan hingga hasil panduan muncul.
5. Periksa persyaratan dokumen dan tahapan pelayanan.
6. Gunakan penjelasan aturan untuk memahami hasil panduan.

### Menyampaikan Kebutuhan

1. Buka menu Kebutuhan.
2. Isi nama pemohon.
3. Pilih jenis layanan.
4. Tuliskan pesan atau kebutuhan.
5. Pastikan seluruh informasi sudah benar.
6. Kirim pengajuan.
7. Pengajuan akan tersimpan dengan status Menunggu.

### Melihat Riwayat Pengajuan

1. Buka menu Riwayat.
2. Periksa daftar pengajuan yang telah dikirim.
3. Gunakan pencarian untuk menemukan pengajuan tertentu.
4. Gunakan filter untuk memilih status pengajuan.
5. Baca catatan admin apabila pengajuan telah diproses.

Pengajuan berstatus Menunggu dapat diedit atau dihapus.
Pengajuan Disetujui atau Ditolak tidak dapat diubah oleh warga.

## 2. Panduan Pengguna Admin

### Mengakses Panel Administrasi

1. Login menggunakan akun yang memiliki role admin.
2. Pilih menu Admin pada navigasi.
3. Sistem menampilkan Panel Administrasi.

Menu Admin hanya tersedia bagi pengguna dengan role admin.

### Mengelola Pengajuan Warga

1. Buka menu Admin.
2. Pilih menu pengelolaan pengajuan warga.
3. Periksa informasi pengajuan.
4. Gunakan filter status apabila diperlukan.
5. Pilih Setujui atau Tolak pada pengajuan berstatus Menunggu.
6. Masukkan catatan admin.

Catatan persetujuan bersifat opsional.
Alasan penolakan wajib diisi minimal 5 karakter.
Panjang catatan maksimal 300 karakter.

7. Konfirmasi keputusan.
8. Sistem memperbarui status pengajuan di Cloud Firestore.
9. Warga dapat melihat keputusan melalui halaman Riwayat.

Pengajuan yang sudah diproses tidak dapat diproses ulang.

### Mengakses Dashboard Pelayanan

1. Buka menu Admin.
2. Pilih Dashboard Admin.
3. Periksa indikator pelayanan yang tersedia.

Dashboard menampilkan:

- Total pengajuan.
- Jumlah pengajuan Menunggu.
- Jumlah pengajuan Disetujui.
- Jumlah pengajuan Ditolak.
- Tingkat persetujuan.
- Tingkat penyelesaian.
- Statistik jumlah pengajuan berdasarkan jenis layanan.

Data dashboard bersumber dari Cloud Firestore.

Statistik jenis layanan menggambarkan permintaan warga,
bukan persentase kapasitas pelayanan yang digunakan.

### Mengelola Basis Pengetahuan

Admin dapat mengelola data panduan layanan, pertanyaan,
aturan keputusan, persyaratan, dan tahapan pelayanan
melalui halaman Kelola Panduan.

## 3. Aktivasi Role Admin

Aktivasi hanya dilakukan oleh pengelola Firebase yang berwenang.

1. Buka Firebase Console.
2. Pilih project ips-guide-2301550010.
3. Buka Cloud Firestore.
4. Pilih collection users.
5. Temukan dokumen UID pengguna yang berwenang.
6. Ubah field role menjadi admin.
7. Login ulang menggunakan akun tersebut.

Pengguna biasa tidak dapat mengubah role sendiri.
Pembatasan akses diterapkan melalui antarmuka, penjagaan
rute, pemeriksaan repository pengajuan admin, dan
Firestore Security Rules.

Jangan membagikan kata sandi akun admin.

## 4. Arti Status Pengajuan

| Status | Keterangan |
| --- | --- |
| Menunggu | Pengajuan belum diproses oleh admin |
| Disetujui | Pengajuan telah diterima oleh admin |
| Ditolak | Pengajuan tidak diterima dan memiliki alasan penolakan |

## 5. Penanganan Kendala

| Kendala | Solusi |
| --- | --- |
| Tidak dapat login | Periksa email, kata sandi, dan koneksi internet |
| Data gagal dimuat | Periksa koneksi dan gunakan tombol Coba Lagi jika tersedia |
| Menu Admin tidak muncul | Pastikan akun memiliki role admin |
| Tampilan website masih lama | Muat ulang halaman atau gunakan browser Incognito |
| Refresh saat offline gagal | Sambungkan kembali perangkat ke internet |
| Pengajuan tidak dapat diedit | Periksa apakah pengajuan sudah diproses |

## 6. Batasan Aplikasi

IPS-Guide merupakan proyek akademik berupa panduan interaktif
layanan administrasi, bukan sistem penerbitan dokumen resmi.

Persetujuan pengajuan dalam aplikasi tidak berarti dokumen
kependudukan resmi telah diterbitkan.

Aplikasi tidak terintegrasi dengan SIAK.

## 7. Keluar dari Aplikasi

Gunakan tombol Keluar untuk mengakhiri sesi pengguna.
Jangan meninggalkan akun dalam keadaan login pada perangkat umum.

## Dokumentasi Pendukung

- [Hasil Pengujian](test-case.md)
- [Bug Log](bug-log.md)
- [README Proyek](../../README.md)


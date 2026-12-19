
# TEST CASE IPS-GUIDE
## Pengujian Aplikasi Minggu 14

**Nama Aplikasi:** IPS-Guide
**Platform:** Flutter Web
**Backend:** Firebase Authentication dan Cloud Firestore
**Lokasi:** Kelurahan Tegalsari
**Tanggal Pengujian Akhir:** 19 Desember 2026

## 1. Tujuan Pengujian

Pengujian dilakukan untuk memastikan seluruh fitur utama aplikasi IPS-Guide berjalan sesuai kebutuhan, meliputi autentikasi, registrasi, validasi formulir, pengelolaan kebutuhan warga, pencarian, filter, panduan layanan, responsivitas, hak akses, dan penanganan gangguan koneksi internet.

Pengujian dilakukan melalui pengujian manual, pengujian otomatis, dan analisis statis kode program.

## 2. Daftar Test Case Manual

| ID | Fitur | Skenario Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status |
|---|---|---|---|---|---|
| TC-01 | Login | Login menggunakan email dan password benar | Berhasil masuk ke Beranda | Beranda berhasil ditampilkan | PASS |
| TC-02 | Login | Login menggunakan password salah | Muncul pesan kesalahan | Pesan kesalahan ditampilkan | PASS |
| TC-03 | Registrasi | Mendaftarkan akun baru dengan data valid | Akun berhasil dibuat | Registrasi berhasil | PASS |
| TC-04 | Validasi Form | Mengirim form kebutuhan dalam keadaan kosong | Validasi kolom wajib muncul | Pesan validasi ditampilkan | PASS |
| TC-05 | Kebutuhan | Mengirim kebutuhan dengan data valid | Data tersimpan di Firestore | Kebutuhan berhasil dikirim | PASS |
| TC-06 | Riwayat | Membuka riwayat kebutuhan | Data kebutuhan ditampilkan | Riwayat berhasil ditampilkan | PASS |
| TC-07 | Pencarian | Mencari kebutuhan berdasarkan kata kunci | Data sesuai kata kunci ditampilkan | Pencarian berjalan sesuai kata kunci | PASS |
| TC-08 | Filter | Memilih filter status kebutuhan | Data sesuai status ditampilkan | Filter berjalan sesuai status | PASS |
| TC-09 | Layanan | Membuka daftar layanan administrasi | Daftar layanan ditampilkan | Daftar layanan berhasil ditampilkan | PASS |
| TC-10 | Panduan | Memilih layanan dan menjawab pertanyaan | Pertanyaan panduan ditampilkan | Alur pertanyaan berjalan | PASS |
| TC-11 | Hasil Panduan | Menyelesaikan pertanyaan panduan | Hasil dan persyaratan ditampilkan | Hasil panduan berhasil ditampilkan | PASS |
| TC-12 | Responsif | Menguji layar 360, 768, dan 1280 piksel | Tampilan menyesuaikan ukuran layar | Tampilan responsif | PASS |
| TC-13 | Hak Akses | Akun warga mencoba membuka halaman Admin | Warga tidak dapat mengakses Admin | Akses Admin dibatasi | PASS |
| TC-14 | Offline | Refresh aplikasi saat koneksi Offline | Aplikasi tetap dapat dimuat atau menampilkan penanganan offline | Browser menampilkan ERR_INTERNET_DISCONNECTED | FAIL |
| TC-15 | Online | Membuka kembali aplikasi setelah koneksi pulih | Website berhasil dimuat kembali | Website dapat dibuka kembali | PASS |

## 3. Rekapitulasi Pengujian Manual

| Keterangan | Jumlah |
|---|---:|
| Total test case | 15 |
| Test case berhasil | 14 |
| Test case gagal | 1 |
| Persentase keberhasilan | 93,33% |

Satu pengujian yang belum memenuhi target adalah pemuatan ulang website dalam kondisi offline.

## 4. Kriteria Keberhasilan

Pengujian dinyatakan memenuhi target apabila:

1. Fitur berjalan sesuai hasil yang diharapkan.
2. Tidak terdapat error yang menghambat fungsi utama.
3. Data tersimpan dan ditampilkan dengan benar.
4. Navigasi berjalan dengan baik.
5. Tampilan responsif pada berbagai ukuran layar.
6. Hak akses pengguna berjalan sesuai peran masing-masing.
7. Aplikasi menyediakan pesan kesalahan yang mudah dipahami.
8. Pengguna dapat melakukan percobaan ulang ketika pengambilan data gagal.

## 5. Pengujian Responsif

| Perangkat | Lebar Layar | Hasil |
|---|---|---|
| Mobile | 360 px | PASS |
| Tablet | 768 px | PASS |
| Desktop | 1280 px | PASS |

Pengujian menunjukkan bahwa tampilan aplikasi dapat menyesuaikan ukuran layar mobile, tablet, dan desktop.

## 6. Pengujian Koneksi Internet

Pada TC-14, ketika browser diatur ke kondisi Offline dan halaman dimuat ulang, browser menampilkan ERR_INTERNET_DISCONNECTED.

Pada TC-15, setelah koneksi dikembalikan ke No throttling dan halaman dimuat ulang, website IPS-Guide berhasil dibuka kembali.

Hasil tersebut menunjukkan bahwa pemuatan awal website pada lingkungan pengujian masih membutuhkan koneksi internet.

Sebagai perbaikan penanganan kegagalan pengambilan data pada halaman Riwayat, aplikasi menyediakan:

- Pesan kesalahan yang mudah dipahami pengguna.
- Informasi untuk memeriksa koneksi internet.
- Tombol Coba Lagi untuk mengulangi pengambilan data.
- Pengaturan provider agar kegagalan dapat ditampilkan tanpa percobaan ulang otomatis secara terus-menerus.

Tombol Coba Lagi telah diuji menggunakan widget test dengan simulasi kegagalan repository.

Perbaikan tersebut menangani kegagalan pengambilan data di dalam aplikasi, tetapi belum membuktikan bahwa website dapat dimuat ulang dalam kondisi offline.

## 7. Pengujian Otomatis

Pengujian otomatis dijalankan menggunakan perintah:

```powershell
flutter test
```

Hasil pengujian akhir:

```text
02:15 +177: All tests passed!
```

| Keterangan | Hasil |
|---|---:|
| Total pengujian | 177 |
| Pengujian berhasil | 177 |
| Pengujian gagal | 0 |
| Persentase keberhasilan | 100% |
| Durasi | 2 menit 15 detik |

Pengujian otomatis mencakup autentikasi, navigasi, panduan layanan, formulir kebutuhan, hak akses, responsivitas, error state, dan mekanisme retry.

Pengujian error state pada halaman Beranda dan Riwayat berhasil setelah penyesuaian test terhadap tampilan pesan kesalahan terbaru.

## 8. Analisis Statis Kode

Analisis kode dilakukan menggunakan perintah:

```powershell
flutter analyze
```

Hasil analisis:

| Kategori | Jumlah |
|---|---:|
| Error | 0 |
| Warning | 0 |
| Info | 43 |

Rincian temuan kategori info:

- deprecated_member_use: 22 temuan.
- avoid_print: 20 temuan.
- prefer_initializing_formals: 1 temuan.

Temuan kategori info dicatat sebagai rekomendasi pemeliharaan kode selanjutnya.

Pemeriksaan tambahan dilakukan menggunakan:

```powershell
git diff --check
```

Tidak terdapat keluaran dari perintah tersebut, sehingga tidak ditemukan masalah whitespace pada perubahan yang diperiksa.

## 9. Dokumentasi Pengujian

Bukti pengujian manual dan otomatis disimpan dalam folder:

```text
docs/minggu-14/screenshots/
```

Dokumentasi tersebut digunakan sebagai bukti pelaksanaan pengujian aplikasi IPS-Guide Minggu 14.

## 10. Kesimpulan

Berdasarkan pengujian manual, sebanyak 14 dari 15 test case berhasil dengan persentase keberhasilan 93,33%.

Seluruh 177 pengujian otomatis berhasil dengan persentase keberhasilan 100%. Analisis statis kode tidak menemukan error maupun warning, tetapi masih terdapat 43 temuan kategori info.

Perbaikan penanganan error state dan mekanisme retry telah berhasil diuji melalui simulasi kegagalan pengambilan data.

Fitur utama IPS-Guide telah memenuhi skenario pengujian yang berhasil. Namun, pemuatan ulang website dalam kondisi offline masih menjadi keterbatasan yang perlu dievaluasi pada pengembangan selanjutnya.

Dokumentasi ini menjadi dasar evaluasi kualitas aplikasi sebelum tahap pengembangan dan penilaian berikutnya.

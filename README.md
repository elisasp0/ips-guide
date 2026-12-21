# IPS-Guide - Aplikasi Panduan Interaktif Layanan Administrasi (Mobile & Web)

Aplikasi panduan interaktif layanan administrasi Kelurahan Tegalsari, Kota Semarang, berbasis Flutter dan Firebase. Aplikasi membantu warga memahami persyaratan pelayanan, menyampaikan kebutuhan, serta memantau keputusan admin.

**Identitas Pengembang**

- Nama: Elisa Sandita Putri
- NIM: 23.01.55.0010
- Kelas: A1
- Program Studi: Sistem Informasi
- Universitas Stikubank (UNISBANK) Semarang
- Mata Kuliah: Mobile and Web Application Development
- Semester: Ganjil 2026/2027

**Akses dan Status Verifikasi**

- Demo Web Publik: [https://ips-guide-2301550010.web.app](https://ips-guide-2301550010.web.app)
- Repository GitHub: [https://github.com/elisasp0/ips-guide](https://github.com/elisasp0/ips-guide)
- Flutter: 3.50.0
- Dart: 3.14.0
- Flutter Test: 198 lulus.
- Firestore Rules Test: 20 lulus.
- Flutter Analyze: 0 error, 0 warning, 26 info.
- Build Web Release: berhasil.
- Firebase Hosting: berhasil.
- Versi: Minggu 15 - 21 Desember 2026.

---

## 1. Masalah & Solusi

Warga sering mengalami kesulitan dalam memahami persyaratan dan tahapan administrasi kependudukan karena kebutuhan setiap pemohon dapat berbeda. Informasi yang kurang jelas dapat menyebabkan warga datang ke kantor kelurahan dengan dokumen yang belum lengkap.

IPS-Guide menyediakan panduan interaktif berdasarkan kondisi warga, informasi persyaratan, tahapan pelayanan, serta fasilitas penyampaian kebutuhan yang dapat ditindaklanjuti oleh admin.

| Peran | Antarmuka | Fitur Utama |
| --- | --- | --- |
| Warga (`warga`) | Beranda, Layanan, Panduan, Riwayat | Panduan KTP-el, KK dan Domisili, formulir kebutuhan, validasi, pencarian, filter, edit dan hapus pengajuan Menunggu, serta catatan keputusan admin. |
| Pengelola (`admin`) | Panel Administrasi | Dashboard pelayanan, persetujuan dan penolakan pengajuan, catatan keputusan, serta pengelolaan basis pengetahuan. |

### Dashboard Pelayanan

Dashboard menggunakan data aktual dari Cloud Firestore.

| Indikator | Hasil Saat Pengujian |
| --- | --- |
| Total pengajuan | 9 |
| Menunggu | 6 |
| Disetujui | 2 |
| Ditolak | 1 |
| Tingkat persetujuan | 66,7% |
| Tingkat penyelesaian | 33,3% |
| Pengajuan KTP-el | 5 |
| Pengajuan KK | 4 |

Tingkat persetujuan dihitung dari jumlah pengajuan disetujui dibagi jumlah pengajuan yang sudah diproses.

Tingkat penyelesaian dihitung dari jumlah pengajuan yang sudah diproses dibagi total pengajuan.

Statistik jenis layanan menunjukkan jumlah permintaan warga, bukan utilisasi kapasitas petugas. Angka dapat berubah sesuai data Firestore.

---

## 2. Arsitektur, Skema Data, & Keamanan

### Tech Stack

| Teknologi | Fungsi |
| --- | --- |
| Flutter dan Dart | Pengembangan antarmuka mobile dan web |
| Material Design | Komponen antarmuka aplikasi |
| GoRouter | Navigasi dan perlindungan rute |
| Riverpod | State management dan dependency injection |
| Firebase Authentication | Registrasi, login, logout dan identitas pengguna |
| Cloud Firestore | Penyimpanan profil, basis pengetahuan dan pengajuan |
| Firebase Hosting | Publikasi aplikasi web |
| Firebase Emulator Suite | Pengujian keamanan Firestore |
| GitHub | Version control dan dokumentasi |

Antarmuka menggunakan NavigationBar pada layar kecil dan NavigationRail pada layar lebar.

### Arsitektur Aplikasi

```mermaid
flowchart TD
    A[Flutter UI] --> B[Riverpod Provider]
    B --> C[Repository dan Service]
    C --> D[Firebase Authentication]
    C --> E[Cloud Firestore]
    F[Firestore Security Rules] --> E
    G[Firebase Hosting] --> A
```

Mesin aturan panduan dan perhitungan KPI dipisahkan dari antarmuka sehingga dapat diuji secara otomatis.

### Koleksi Cloud Firestore

| Collection | Fungsi |
| --- | --- |
| `users` | Profil pengguna dan role |
| `services` | Master layanan administrasi |
| `questions` | Pertanyaan panduan |
| `rules` | Aturan keputusan panduan |
| `requirements` | Persyaratan dokumen |
| `steps` | Tahapan pelayanan |
| `kebutuhan_warga` | Pengajuan dan keputusan admin |

Collection `rules` merupakan basis aturan panduan, bukan Firestore Security Rules.

### Struktur Dokumen Pengajuan

| Field | Tipe | Keterangan |
| --- | --- | --- |
| `id` | string | ID dokumen |
| `pemilikUid` | string | UID pemilik pengajuan |
| `namaPemohon` | string | Nama pemohon |
| `serviceId` | string | ID layanan |
| `serviceNama` | string | Nama layanan |
| `pesan` | string | Isi kebutuhan warga |
| `dibuatPada` | timestamp | Waktu pembuatan |
| `status` | string | Menunggu, Disetujui, Ditolak |
| `diubahPada` | timestamp/null | Waktu perubahan |
| `catatanAdmin` | string/opsional | Catatan keputusan |
| `diprosesPada` | timestamp/opsional | Waktu keputusan |
| `diprosesOleh` | string/opsional | UID admin |

### Keamanan Multi-Role (RBAC 3 Lapis)

1. **UI dan Routing:** Menu Admin hanya tampil bagi akun admin. Pengguna warga tidak dapat mengakses rute admin.
2. **Repository:** Repository pengajuan admin memeriksa role, validasi catatan dan status pengajuan sebelum melakukan transaksi keputusan.
3. **Server:** Firestore Security Rules membatasi akses berdasarkan autentikasi, kepemilikan dokumen dan role pengguna.

Ketentuan keamanan:

- Registrasi melalui aplikasi menghasilkan akun warga.
- Pengguna tidak dapat menaikkan role sendiri menjadi admin.
- Warga hanya dapat membaca pengajuan miliknya.
- Warga hanya dapat mengubah atau menghapus pengajuan sendiri yang masih Menunggu.
- Admin dapat membaca seluruh pengajuan dan memberikan keputusan.
- Pengajuan yang sudah diproses tidak dapat diputuskan ulang.
- Perubahan basis pengetahuan hanya diperbolehkan untuk admin.

Security Rules telah dipublikasikan dan diuji melalui 20 skenario Firebase Emulator.

---

## 3. Cara Menjalankan Lokal

### Prasyarat

- Flutter SDK dan Dart.
- Google Chrome.
- Node.js dan npm.
- Firebase CLI.
- Java 21 untuk Firebase Emulator.

### Langkah Menjalankan

Clone repository:

```bash
git clone https://github.com/elisasp0/ips-guide.git
cd ips-guide
```

Unduh dependensi:

```bash
flutter pub get
```

Pastikan konfigurasi Firebase pada `lib/firebase_options.dart` sesuai dengan proyek yang digunakan.

Aktifkan Firebase Authentication Email/Password dan siapkan Cloud Firestore beserta data basis pengetahuan apabila menggunakan proyek Firebase baru.

Jalankan aplikasi:

```bash
flutter run -d chrome
```

### Pemeriksaan Kualitas Kode

```bash
flutter analyze
flutter test
```

### Pengujian Firestore Rules

Jalankan emulator pada terminal pertama:

```powershell
firebase.cmd emulators:start --only firestore --project ips-guide-2301550010
```

Pada terminal kedua:

```powershell
cd firestore-tests
npm.cmd ci
node --test rules.test.cjs
```

Pengujian menggunakan emulator lokal pada port 8080. Skrip membersihkan data emulator sebelum setiap kasus pengujian. Jangan gunakan emulator yang berisi data penting.

---

## 4. Panduan Penggunaan & Aktivasi Akun Admin

### A. Alur Warga

1. Buka website IPS-Guide.
2. Registrasi akun apabila belum memiliki akun.
3. Login menggunakan email dan kata sandi.
4. Pilih layanan KTP-el, KK atau Domisili.
5. Jawab pertanyaan panduan sesuai kondisi pemohon.
6. Baca hasil panduan, persyaratan dan tahapan pelayanan.
7. Isi formulir kebutuhan warga.
8. Kirim pengajuan.
9. Buka menu Riwayat untuk memantau status.
10. Gunakan pencarian dan filter sesuai kebutuhan.
11. Baca catatan admin setelah pengajuan diproses.

Pengajuan Menunggu dapat diedit atau dihapus. Pengajuan Disetujui dan Ditolak tidak dapat diubah kembali oleh warga.

### B. Mengaktifkan Akun Admin

Aktivasi hanya dilakukan oleh pengelola Firebase yang berwenang.

1. Buat akun melalui halaman registrasi.
2. Buka Firebase Console.
3. Pilih project `ips-guide-2301550010`.
4. Buka Cloud Firestore.
5. Pilih collection `users`.
6. Pilih dokumen berdasarkan UID akun.
7. Ubah field `role` menjadi `admin`.
8. Login ulang menggunakan akun tersebut.

Kredensial admin tidak dicantumkan dalam repository.

### C. Alur Admin

1. Login menggunakan akun admin.
2. Pilih menu Admin.
3. Buka Dashboard Pelayanan untuk melihat KPI.
4. Buka Pengajuan Warga untuk melihat seluruh pengajuan.
5. Pilih pengajuan berstatus Menunggu.
6. Klik Setujui atau Tolak.
7. Masukkan catatan keputusan.
8. Konfirmasi keputusan.
9. Gunakan Kelola Panduan untuk mengelola basis pengetahuan.

Catatan persetujuan bersifat opsional. Alasan penolakan wajib minimal 5 karakter setelah dipangkas oleh aplikasi. Panjang catatan maksimal 300 karakter.

Keputusan admin akan tampil pada riwayat pengajuan warga.

Panduan lengkap: [Panduan Pengguna IPS-Guide](docs/minggu-15/panduan-pengguna.md).

---

## 5. Build & Deploy ke Firebase Hosting

### Pemeriksaan Sebelum Deployment

```powershell
flutter analyze
flutter test
```

### Instalasi Firebase CLI

```powershell
npm.cmd install -g firebase-tools
firebase.cmd login --reauth
firebase.cmd projects:list
```

### Build Web Release

```powershell
flutter build web --release
```

### Deployment Hosting dan Security Rules

```powershell
firebase.cmd deploy --only hosting,firestore:rules --project ips-guide-2301550010
```

Untuk perubahan antarmuka saja:

```powershell
firebase.cmd deploy --only hosting --project ips-guide-2301550010
```

Deployment membutuhkan akun Firebase yang memiliki izin pada proyek.

Konfigurasi Hosting menggunakan direktori `build/web` dan SPA rewrite menuju `/index.html`.

### Hasil Deployment

- Build web release: berhasil.
- Publikasi Firestore Security Rules: berhasil.
- Firebase Hosting: berhasil.
- Login warga dan admin: berhasil.
- Navigasi Admin pada website publik: berhasil.
- Pembatasan akses admin oleh warga: berhasil.

**Website aktif: [IPS-Guide](https://ips-guide-2301550010.web.app)**

---

## 6. Struktur Proyek

```text
ips_guide/
|-- firebase.json
|-- firestore.rules
|-- .firebaserc
|-- lib/
|   |-- main.dart
|   |-- firebase_options.dart
|   |-- app/
|   |   |-- router.dart
|   |   `-- shell.dart
|   |-- domain/
|   |   `-- entities/
|   |       `-- kebutuhan_warga.dart
|   |-- data/
|   |   `-- repositories/
|   |       |-- admin_kebutuhan_repository.dart
|   |       |-- firebase_auth_repository.dart
|   |       `-- firestore_knowledge_base_repository.dart
|   |-- services/
|   |   `-- layanan_firestore.dart
|   `-- features/
|       |-- auth/
|       |-- kebutuhan/
|       `-- admin/
|           |-- application/
|           |   |-- admin_providers.dart
|           |   `-- admin_dashboard_metrics.dart
|           `-- presentation/
|               |-- admin_page.dart
|               |-- admin_dashboard_page.dart
|               `-- admin_pengajuan_page.dart
|-- assets/
|   `-- seed/
|-- test/
|   `-- admin/
|       |-- admin_page_test.dart
|       |-- admin_dashboard_metrics_test.dart
|       `-- admin_pengajuan_page_test.dart
|-- firestore-tests/
|   |-- package.json
|   |-- package-lock.json
|   `-- rules.test.cjs
|-- docs/
|   |-- desain/
|   |-- screenshots/
|   |-- minggu-14/
|   `-- minggu-15/
|       |-- screenshots/
|       |-- test-case.md
|       |-- bug-log.md
|       `-- panduan-pengguna.md
`-- README.md
```

Struktur tersebut menampilkan bagian utama proyek dan file yang berkaitan dengan pengembangan Minggu 15.

---

## 7. Pengujian & Pemecahan Masalah Singkat

### Hasil Pengujian Otomatis

| Pengujian | Lulus | Gagal |
| --- | --- | --- |
| Flutter Test | 198 | 0 |
| Firestore Rules Test | 20 | 0 |
| Total | 218 | 0 |

### Hasil Analisis Kode

| Kategori | Jumlah |
| --- | --- |
| Error | 0 |
| Warning | 0 |
| Info | 26 |

Temuan kategori info terdiri dari 25 informasi deprecated Material dan satu saran constructor. Target analyzer tanpa temuan belum tercapai.

### Pengujian Manual

| Skenario | Status |
| --- | --- |
| Login warga dan admin | PASS |
| Persetujuan pengajuan | PASS |
| Validasi alasan penolakan | PASS |
| Penolakan pengajuan | PASS |
| Catatan admin pada riwayat | PASS |
| Pencarian dan filter | PASS |
| Pembatasan akses admin | PASS |
| Dashboard data Firestore | PASS |
| Website publik | PASS |
| Navigasi admin website publik | PASS |

Persetujuan dan penolakan diuji pada versi lokal yang terhubung ke Firestore. Hasil keputusan juga berhasil ditampilkan pada website publik.

### Pemecahan Masalah

| Gejala | Solusi |
| --- | --- |
| Firebase CLI tidak dapat dijalankan di PowerShell | Gunakan firebase.cmd |
| 401 Unauthenticated | Jalankan firebase.cmd login --reauth |
| Login tidak berhasil | Periksa Email/Password Authentication dan kredensial |
| Permission denied | Periksa role, kepemilikan data dan Firestore Rules |
| Menu Admin tidak muncul | Pastikan field role bernilai admin |
| Website menampilkan versi lama | Muat ulang atau gunakan Incognito |
| Halaman 404 saat refresh | Periksa konfigurasi SPA rewrite |
| Data gagal dimuat | Periksa koneksi dan gunakan Coba Lagi jika tersedia |
| Refresh browser saat offline gagal | Sambungkan kembali koneksi internet |

### Dokumentasi Pengujian

- [Test Case Minggu 15](docs/minggu-15/test-case.md)
- [Bug Log Minggu 15](docs/minggu-15/bug-log.md)
- [Panduan Pengguna](docs/minggu-15/panduan-pengguna.md)
- [Test Case Minggu 14](docs/minggu-14/test-case.md)
- [Bug Log Minggu 14](docs/minggu-14/bug-log.md)

---

## 8. Tangkapan Layar

### A. Antarmuka Panduan Warga

| Beranda | Pilih Layanan |
| --- | --- |
| ![Beranda](docs/screenshots/01-beranda.png) | ![Pilih Layanan](docs/screenshots/02-pilih-layanan.png) |

| Pertanyaan Panduan | Hasil Panduan |
| --- | --- |
| ![Pertanyaan](docs/screenshots/03-pertanyaan-panduan.png) | ![Hasil](docs/screenshots/04-hasil-panduan.png) |

Tangkapan layar di atas merupakan dokumentasi versi pengembangan sebelumnya.

### B. Website Publik

**Halaman Login**

![Login Publik](docs/minggu-15/screenshots/16-halaman-login-website-publik.png)

**Beranda Warga**

![Beranda Publik](docs/minggu-15/screenshots/17-beranda-warga-website-publik.png)

**Riwayat Pengajuan**

![Riwayat Publik](docs/minggu-15/screenshots/18-riwayat-warga-website-publik.png)

**Filter Status Ditolak**

![Filter](docs/minggu-15/screenshots/19-filter-ditolak-website-publik.png)

### C. Dashboard dan Persetujuan Admin

**Panel Administrasi**

![Panel Admin](docs/minggu-15/screenshots/01-panel-administrasi.png)

**Dashboard Pelayanan**

![Dashboard](docs/minggu-15/screenshots/09-dashboard-kpi-terbaru.png)

**Daftar Pengajuan Warga**

![Pengajuan](docs/minggu-15/screenshots/03-pengajuan-warga.png)

**Hasil Persetujuan Admin**

![Persetujuan](docs/minggu-15/screenshots/04-hasil-persetujuan-admin.png)

**Validasi Alasan Penolakan**

![Validasi](docs/minggu-15/screenshots/05-validasi-alasan-penolakan.png)

### D. Bukti Keamanan dan Pengujian Otomatis

**Pengujian RBAC**

![RBAC](docs/minggu-15/screenshots/08b-hasil-pengujian-rbac.png)

**Flutter Test - 198 Pengujian Lulus**

![Flutter Test](docs/minggu-15/screenshots/11-hasil-flutter-test-final.png)

**Firestore Rules - 20 Pengujian Lulus**

![Firestore Test](docs/minggu-15/screenshots/13-hasil-pengujian-firestore-rules.png)

### E. Bukti Build dan Deployment

**Build Web Release**

![Build Web](docs/minggu-15/screenshots/14-hasil-build-web-release.png)

**Firebase Hosting**

![Deployment](docs/minggu-15/screenshots/15-hasil-deployment-firebase.png)

Seluruh bukti tambahan tersedia pada [folder screenshot Minggu 15](docs/minggu-15/screenshots/).

---

## Dokumentasi Desain dan Presentasi

### Artefak Desain

| Artefak | Dokumen |
| --- | --- |
| Persona dan User Story | [Minggu 2](docs/desain/minggu-02-persona-user-story.docx) |
| User Flow dan Sitemap | [Minggu 3](docs/desain/minggu-03-user-flow-sitemap.docx) |
| Wireframe dan Gaya Visual | [Minggu 4](docs/desain/minggu-04-wireframe-figma.docx) |
| Rancangan Arsitektur | [Dokumentasi](docs/RANCANGAN-ARSITEKTUR.md) |
| Pengujian Formulir | [Dokumentasi](docs/UJI-FORM.md) |

### Figma

[Rancangan Wireframe IPS-Guide](https://www.figma.com/design/R4cNNK3IPYIFB5Hwm3dVp5/23.01.55.0010-%E2%80%93-IPS-Guide-%E2%80%93-Wireframe?node-id=0-1&t=4gIjUGHjf0mNF3NS-1)

### Video Presentasi UTS

[Video Presentasi IPS-Guide](https://youtu.be/EnlbKMQutEw)

Status video: Unlisted.

- [Rencana Video](docs/RENCANA-VIDEO.md)
- [Naskah Video](docs/NASKAH-VIDEO.md)

---

## Batasan dan Pengembangan Selanjutnya

- IPS-Guide merupakan proyek akademik, bukan sistem penerbitan dokumen kependudukan resmi.
- Aplikasi tidak terintegrasi dengan SIAK.
- Persetujuan pengajuan bukan penerbitan dokumen resmi.
- Refresh browser ketika offline masih menjadi keterbatasan.
- Flutter Analyze masih memiliki 26 temuan kategori info.
- Statistik layanan mengukur permintaan, bukan kapasitas pelayanan.
- Pengujian keamanan mencakup skenario terpilih, bukan audit keamanan menyeluruh.
- Pengujian perangkat mobile fisik pada versi deployment terbaru belum dikonfirmasi.

---

## Lisensi & Kredit

Dikembangkan oleh Elisa Sandita Putri (23.01.55.0010) sebagai proyek individu mata kuliah Mobile and Web Application Development, Program Studi Sistem Informasi, Universitas Stikubank (UNISBANK) Semarang.

Struktur dokumentasi mengacu pada contoh proyek RoomBook yang disediakan dosen pengampu:

[Repository RoomBook - Referensi Pembelajaran](https://github.com/iggbudi/orderruangan)

Proyek dikembangkan untuk keperluan pembelajaran akademik. Lisensi distribusi khusus belum ditetapkan.

---

**IPS-Guide - Panduan Interaktif Layanan Administrasi Kelurahan Tegalsari.**

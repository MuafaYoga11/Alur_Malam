# 🎬 Alur Malam

Aplikasi katalog serial televisi yang dibuat menggunakan **Flutter dan Dart**. Aplikasi mengambil data dari **TVMaze API**, mengubah JSON menjadi objek Dart, lalu menampilkannya dalam katalog dan halaman detail.

Proyek ini dikembangkan dari aplikasi katalog sederhana menjadi aplikasi dengan halaman login, panel katalog yang dapat ditarik ke atas, detail serial, serta pengaturan nama dan foto profil. Desain menggunakan tema panggung dengan tirai burgundy, aksen oranye, dan panel ivory.

## 📱 Tampilan Aplikasi

Berikut pratinjau halaman login, katalog, dan pengaturan:

<p align="center">
  <img src="login.png" width="28%" alt="Halaman login Alur Malam">
  <img src="home.png" width="28%" alt="Halaman katalog Alur Malam">
  <img src="settings.png" width="28%" alt="Halaman pengaturan Alur Malam">
</p>

Pratinjau menggunakan data contoh dan placeholder poster. Pada aplikasi, judul, genre, poster, serta informasi detail dimuat dari TVMaze.

| Halaman | Isi |
|---|---|
| Login | Latar tirai, kolom username dan password, serta tombol teks Login |
| Home | Nama pengguna, foto profil, pengaturan, dan katalog serial |
| Detail | Poster, judul, genre, tanggal premier dan berakhir, negara, serta rating |
| Setting | Pemilihan foto profil, perubahan nama, dan logout |

Warna utama aplikasi:

| Warna | Kode | Penggunaan |
|---|---|---|
| Burgundy | `#800020` | Latar utama |
| Golden orange | `#F19B03` | Judul, aksen poster, dan garis kolom login |
| Ivory | `#FFFFF0` | Panel katalog dan detail |
| Ungu | `#3D2447` | Tombol kembali dan pengaturan |
| Beige | `#F0E7D8` | Latar informasi negara dan rating |

Font yang digunakan adalah **Cinzel**, **Inter**, dan **Ndot57Caps**. Efek glass dibuat menggunakan `BackdropFilter`, warna transparan, dan garis tepi.

## 🚀 Teknologi yang Digunakan

| Teknologi | Kegunaan |
|---|---|
| Flutter | Membangun antarmuka aplikasi |
| Dart | Bahasa pemrograman aplikasi |
| TVMaze API | Sumber data serial televisi |
| http | Mengirim HTTP request |
| jsonDecode() | Mengubah respons JSON menjadi data Dart |
| FutureBuilder | Menampilkan hasil request, loading, dan error |
| StatefulWidget dan setState() | Mengelola state halaman |
| ChangeNotifier dan ListenableBuilder | Memperbarui UI saat profil atau pilihan serial berubah |
| DraggableScrollableSheet | Membuat panel katalog yang dapat ditarik |
| DraggableScrollableNotification | Memantau perubahan ukuran panel katalog |
| MethodChannel | Komunikasi antara Flutter dan kode Android |
| Kotlin | Menangani penyimpanan profil dan pemilihan foto di Android |
| Android SharedPreferences | Menyimpan nama, sesi lokal, dan pilihan serial |
| Android document picker | Memilih foto profil dari perangkat |

## 🔄 Alur Kerja Aplikasi

Alur penggunaan aplikasi:

```text
Buka aplikasi
      │
      ▼
Periksa sesi lokal
      │
      ├── Belum login → Isi username dan password → Login
      │
      ▼
Halaman Home
      │
      ├── Tarik panel → Perluas katalog
      ├── Tekan tambah/centang → Ubah pilihan serial
      ├── Tekan poster/judul → Halaman Detail
      └── Tekan pengaturan → Ubah nama/foto atau Logout
```

Alur pengambilan data:

```text
Flutter App
    │ HTTP GET
    ▼
TVMaze API
    │ JSON Response
    ▼
jsonDecode()
    ▼
Film.fromJson()
    ▼
List<Film> — maksimal 5 serial pertama
    ▼
Katalog dan halaman detail
```

Perubahan profil dikelola oleh `ProfileStore`. Pada Android, data disimpan melalui `MethodChannel` ke `SharedPreferences`, sedangkan foto disalin ke direktori internal aplikasi.

## 📂 Struktur Project

```text
Alur_Malam_UI/
├── android/
│   └── app/src/main/
│       ├── AndroidManifest.xml
│       └── kotlin/com/example/uts/
│           └── MainActivity.kt
├── assets/
│   ├── Burgundy velvet curtains with golden tassels.png
│   └── ... resource SVG asli
├── fonts/
│   ├── Cinzel.ttf
│   ├── Cinzel-LICENSE.txt
│   ├── Inter_18pt-Regular.ttf
│   └── Ndot57Caps-Regular.otf
├── lib/
│   ├── main.dart
│   ├── model/
│   │   └── film.dart
│   ├── pages/
│   │   ├── login_page.dart
│   │   ├── home_page.dart
│   │   ├── detail_page.dart
│   │   └── settings_page.dart
│   ├── service/
│   │   ├── tvmaze_service.dart
│   │   └── profile_store.dart
│   ├── theme/
│   │   └── app_theme.dart
│   └── widgets/
│       └── ui.dart
├── test/
│   ├── widget_test.dart
│   └── tvmaze_service_test.dart
├── docs/images/
├── analysis_options.yaml
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

### main.dart

Titik awal aplikasi. Menginisialisasi Flutter, memulihkan profil lokal, mengatur tema, dan menampilkan halaman login atau home sesuai status sesi.

### model/film.dart

Model `Film` menyimpan ID, judul, genre, URL poster, tanggal premier, tanggal berakhir, negara, dan rating. Factory `Film.fromJson()` memetakan data TVMaze serta menyediakan nilai pengganti ketika data opsional tidak tersedia.

### pages/

- `login_page.dart`: form login dan validasi kolom wajib.
- `home_page.dart`: header profil, katalog, panel tarik, refresh, loading, dan retry.
- `detail_page.dart`: informasi lengkap serial dan tombol pilihan.
- `settings_page.dart`: perubahan foto, penyimpanan nama, dan logout.

### service/tvmaze_service.dart

Mengirim request ke TVMaze, memeriksa status HTTP, memberi batas waktu request 20 detik, dan mengubah lima data serial pertama menjadi `List<Film>`.

### service/profile_store.dart

Mengelola nama, foto, status sesi, dan serial yang dipilih. Perubahan state diteruskan ke UI melalui `ChangeNotifier`. Penyimpanan profil dan pemilihan foto Android menggunakan channel `alur_malam/profile`.

### theme/app_theme.dart dan widgets/ui.dart

`app_theme.dart` menyimpan warna dan gaya judul. `ui.dart` berisi komponen yang digunakan kembali, seperti glass, avatar, tombol kembali, dan poster.

### MainActivity.kt

Menangani method `load`, `save`, dan `pickPhoto` dari Flutter. Foto dipilih menggunakan document picker Android dan disalin ke penyimpanan internal aplikasi.

## 🌐 API TVMaze

Endpoint yang digunakan:

```text
https://api.tvmaze.com/shows
```

Data yang digunakan:

```text
id
name
genres
image.medium
premiered
ended
network.country.code
network.country.name
webChannel.country.code
webChannel.country.name
rating.average
```

Negara diambil dari `network.country`, atau dari `webChannel.country` jika data negara jaringan tidak tersedia. Bendera ditampilkan menggunakan emoji negara sesuai dukungan sistem.

Aplikasi menampilkan **maksimal lima serial pertama** dari respons. Katalog ini bukan daftar serial terbaru atau hasil pengurutan berdasarkan rating.

## 📦 Package

Dependency utama pada `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.2
  cupertino_icons: ^1.0.8
```

Dependency pengembangan:

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
```

`http` digunakan untuk akses API. Ikon pada UI menggunakan Material Icons. Fitur penyimpanan profil dan pemilihan foto memakai kode Android melalui platform channel, tanpa package pemilih foto tambahan.

## ⚙️ Persiapan Project

Siapkan Flutter SDK yang menyertakan **Dart 3.13.2 atau lebih baru dalam seri 3.x**, Android SDK, serta emulator atau perangkat Android.

Untuk versi ZIP yang sudah diperbaiki, ekstrak proyek lalu masuk ke direktori yang berisi `pubspec.yaml`:

```bash
cd Alur_Malam_UI
flutter pub get
flutter devices
flutter run
```

Repositori awal tersedia di [MuafaYoga11/Alur_Malam](https://github.com/MuafaYoga11/Alur_Malam). Jika menggunakan repositori tersebut, pastikan kode sudah diperbarui dengan versi UI yang dijelaskan di README ini.

### Login aplikasi

Login saat ini berupa **simulasi lokal**. Username dan password apa saja diterima selama keduanya diisi. Contoh:

```text
Username: ADMIN
Password: 123456
```

Tekan tulisan **Login**, atau tombol selesai pada keyboard saat berada di kolom password. Password tidak disimpan dan belum diverifikasi ke server.

### Mengubah profil

1. Tekan ikon pengaturan pada halaman home.
2. Tekan foto profil untuk memilih gambar.
3. Ubah kolom Nama, lalu tekan ikon centang untuk menyimpan.
4. Kembali ke home untuk melihat nama yang diperbarui.

Penyimpanan profil dan pemilihan foto ditujukan untuk **Android**. Logout mengakhiri sesi lokal dan mengembalikan pengguna ke halaman login.

### Pengujian dan build

```bash
flutter analyze
flutter test
flutter build apk --debug
```

Analisis kode dan sembilan pengujian otomatis telah lulus pada versi perbaikan. Pengujian meliputi model/API, login, detail, pilihan serial, perluasan panel, perubahan nama, retry, dan logout. Pemilih foto serta penyimpanan native tetap perlu diperiksa langsung pada perangkat Android.

## 🤖 Android Internet Permission

Izin internet sudah dicantumkan pada `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Letaknya di dalam `<manifest>` dan di luar `<application>`. Koneksi internet diperlukan untuk mengambil daftar serial dan poster. Pemilihan foto memakai document picker, sehingga aplikasi tidak meminta akses menyeluruh ke galeri.

## 🎯 Konsep yang Dipelajari

- Penyusunan layout Flutter dengan `Column`, `Row`, `Stack`, dan `Positioned`.
- Pembuatan komponen widget yang dapat digunakan kembali.
- Penggunaan warna, font lokal, dan asset gambar.
- Efek glass menggunakan `BackdropFilter`.
- Panel interaktif dengan `DraggableScrollableSheet`.
- Request HTTP, REST API, JSON, dan pemetaan model Dart.
- Pemrosesan asynchronous dengan `Future`, `async`, dan `await`.
- Manajemen state dengan `setState`, `ChangeNotifier`, dan `ListenableBuilder`.
- Navigasi antarhalaman dan validasi form.
- Komunikasi Flutter–Android melalui `MethodChannel`.
- Penyimpanan lokal dan pemilihan dokumen Android.
- Pengujian widget dan layanan API menggunakan mock.

## 🧩 Fitur Utama

### 🔐 Login Lokal

Form username dan password dengan validasi isian wajib. Status sesi disimpan secara lokal pada Android.

### 🎬 Katalog Serial

Menampilkan lima serial dari TVMaze beserta judul, genre, dan poster. Panel ivory dapat ditarik ke atas untuk memperluas area katalog.

### 🔄 Refresh dan Retry

Pengguna dapat menarik katalog ke bawah untuk memuat ulang data. Tombol **Coba Lagi** tersedia ketika request gagal atau data kosong.

### 🖼️ Poster Serial

Poster dimuat dari URL TVMaze. Jika tidak tersedia atau gagal dimuat, area poster menampilkan placeholder abu-abu.


### 📋 Detail Serial

Tekan poster atau judul untuk melihat genre, tanggal premier, tanggal berakhir, negara, dan rating. Tombol pilihan serial juga tersedia di halaman detail.

### 👤 Pengaturan Profil

Pengguna dapat mengganti foto profil, mengubah nama yang tampil pada home, serta melakukan logout.

## ⚠️ Penanganan Kondisi Data

Aplikasi menangani:

- Loading selama request berlangsung.
- Respons HTTP gagal dan request yang melewati batas waktu.
- Data katalog kosong serta percobaan ulang.
- Poster yang kosong atau gagal dimuat.
- Genre, tanggal, negara, dan rating yang tidak tersedia.
- Username atau password yang belum diisi.
- Pembatalan pemilihan foto oleh pengguna.
- Kegagalan penyimpanan perubahan profil.

Jika tanggal akhir tidak tersedia, aplikasi menampilkan **Belum tersedia**. Jika rating tidak ada, aplikasi menampilkan tanda **—**. Negara yang tidak diketahui ditampilkan sebagai globe.

## 🛠️ Pengembangan Selanjutnya

- Autentikasi akun melalui backend.
- Pencarian serial berdasarkan judul.
- Filter genre dan pengurutan katalog.
- Pagination untuk menampilkan lebih banyak serial.
- Halaman khusus serial yang dipilih.
- Cache katalog untuk penggunaan offline.
- Pengujian integrasi pada perangkat Android.
- Dukungan penyimpanan profil dan pemilihan foto untuk platform lain.

## 📚 Tujuan Pembelajaran

Proyek ini digunakan untuk mempelajari hubungan antara desain GUI, data API, state aplikasi, dan penyimpanan lokal.

```text
Rancangan GUI
    ↓
Widget dan navigasi Flutter
    ↓
HTTP Request dan JSON
    ↓
Model Film
    ↓
Katalog serta detail dinamis
    ↓
Interaksi pengguna dan state profil
    ↓
Penyimpanan lokal Android
```

Pemisahan kode ke dalam model, halaman, layanan, tema, dan widget membantu proses membaca, menguji, serta mengembangkan aplikasi secara bertahap.

## 👨‍💻 Project

**Alur Malam**

Dibangun menggunakan **Flutter + Dart + TVMaze API**, dengan integrasi native Android menggunakan **Kotlin**.

Repositori: [MuafaYoga11/Alur_Malam](https://github.com/MuafaYoga11/Alur_Malam).

# F-NET Billing App

F-NET adalah aplikasi billing warnet berbasis mobile yang dibuat menggunakan Flutter dan Dart. Aplikasi ini dirancang untuk membantu pengelolaan warnet agar lebih mudah, rapi, dan efisien. Sistem ini memiliki fitur utama seperti login, register, pengelolaan data komputer, pengelolaan data member, booking komputer, proses billing, serta riwayat transaksi.

Aplikasi ini menggunakan Flutter sebagai frontend, PHP sebagai backend API, dan MySQL sebagai database. Dengan sistem ini, admin dapat memantau status komputer, menjalankan billing, menghentikan billing, serta melihat total transaksi yang sudah selesai.

## Fitur Aplikasi

### Admin

* Login admin
* Mengelola data komputer
* Menambah, mengedit, dan menghapus komputer
* Mengelola data member
* Menambah, mengedit, dan menghapus member
* Melihat permintaan booking dari member
* Menyetujui atau menolak booking
* Memulai billing komputer
* Menghentikan billing komputer
* Melihat riwayat billing
* Menghapus salah satu atau semua riwayat billing
* Melihat total semua transaksi

### Member

* Register akun member
* Login member
* Melihat daftar komputer
* Melakukan booking komputer
* Melihat status booking

## Teknologi yang Digunakan

* Flutter
* Dart
* PHP
* MySQL
* XAMPP
* REST API
* Android Studio / Visual Studio Code

## Struktur Folder Utama

```text
f_net/
├── android/
├── assets/
├── lib/
│   ├── pages/
│   ├── services/
│   ├── theme/
│   └── main.dart
├── pubspec.yaml
└── README.md
```

Folder API PHP:

```text
f_net_api/
├── db_connect.php
├── login.php
├── register.php
├── get_computers.php
├── add_computer.php
├── update_computer.php
├── delete_computer.php
├── get_members.php
├── add_member.php
├── update_member.php
├── delete_member.php
├── create_booking.php
├── get_bookings.php
├── get_member_bookings.php
├── update_booking_status.php
├── start_billing.php
├── stop_billing.php
├── get_active_sessions.php
└── get_billing_history.php
```

## Cara Menjalankan Project

### 1. Clone Repository

```bash
git clone https://github.com/username/f-net-billing-app.git
```

Masuk ke folder project:

```bash
cd f-net-billing-app
```

### 2. Install Dependency Flutter

```bash
flutter pub get
```

### 3. Siapkan Backend PHP

Pindahkan folder API ke:

```text
C:/xampp/htdocs/f_net_api/
```

Lalu jalankan XAMPP:

```text
Apache
MySQL
```

### 4. Import Database

Buat database di phpMyAdmin dengan nama:

```text
f_net_db
```

Pastikan tabel yang digunakan sudah tersedia, seperti:

```text
users
computers
bookings
sessions
```

### 5. Sesuaikan Base URL API

Buka file:

```text
lib/services/api_service.dart
```

Sesuaikan IP server API:

```dart
static const String baseUrl = 'http://IP-LAPTOP/f_net_api';
```

Contoh:

```dart
static const String baseUrl = 'http://192.168.1.10/f_net_api';
```

Jika menggunakan emulator Android:

```dart
static const String baseUrl = 'http://10.0.2.2/f_net_api';
```

### 6. Jalankan Aplikasi

```bash
flutter run
```

## Build APK Release

Untuk membuat aplikasi menjadi APK release:

```bash
flutter clean
flutter pub get
flutter build apk --release
```

File APK akan berada di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Catatan

* Pastikan HP dan laptop berada dalam jaringan WiFi yang sama jika aplikasi dijalankan di HP asli.
* Pastikan XAMPP Apache dan MySQL aktif.
* Pastikan base URL di `api_service.dart` sudah sesuai dengan IP laptop.
* Jangan upload folder `build`, `.dart_tool`, `.idea`, dan `.vscode` ke GitHub.

## Tentang Project

Project ini dibuat sebagai aplikasi billing warnet sederhana untuk membantu admin dalam mengelola komputer, member, booking, dan transaksi billing. Aplikasi ini cocok digunakan sebagai project tugas kuliah, UAS, atau project akhir berbasis mobile programming.

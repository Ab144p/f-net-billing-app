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

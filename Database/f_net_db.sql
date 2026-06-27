-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Waktu pembuatan: 25 Jun 2026 pada 13.58
-- Versi server: 10.4.32-MariaDB
-- Versi PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `f_net_db`
--

-- --------------------------------------------------------

--
-- Struktur dari tabel `bookings`
--

CREATE TABLE `bookings` (
  `id` int(11) NOT NULL,
  `userId` int(11) NOT NULL,
  `namaMember` varchar(100) NOT NULL,
  `computerId` int(11) NOT NULL,
  `nomorKomputer` varchar(20) NOT NULL,
  `kategori` varchar(20) NOT NULL,
  `durasiJam` int(11) NOT NULL,
  `totalHarga` decimal(12,2) NOT NULL,
  `tanggal` varchar(50) NOT NULL,
  `status` enum('Menunggu','Disetujui','Ditolak','Selesai') NOT NULL DEFAULT 'Menunggu',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `bookings`
--

INSERT INTO `bookings` (`id`, `userId`, `namaMember`, `computerId`, `nomorKomputer`, `kategori`, `durasiJam`, `totalHarga`, `tanggal`, `status`, `created_at`) VALUES
(1, 4, 'ica', 11, 'VIP-01', 'VIP', 2, 12000.00, '2026-06-25 06:43:40', 'Selesai', '2026-06-25 04:43:40'),
(2, 3, 'abe', 16, 'SVIP-01', 'SVIP', 1, 10000.00, '2026-06-25 06:53:33', 'Disetujui', '2026-06-25 04:53:33'),
(3, 3, 'abe', 12, 'VIP-02', 'VIP', 1, 6000.00, '2026-06-25 07:14:21', 'Selesai', '2026-06-25 05:14:21'),
(4, 15, 'riki', 3, 'REG-03', 'Reguler', 2, 8000.00, '2026-06-25 08:56:52', 'Selesai', '2026-06-25 06:56:52');

-- --------------------------------------------------------

--
-- Struktur dari tabel `computers`
--

CREATE TABLE `computers` (
  `id` int(11) NOT NULL,
  `nomor` varchar(20) NOT NULL,
  `kategori` enum('Reguler','VIP','SVIP') NOT NULL DEFAULT 'Reguler',
  `spesifikasi` text NOT NULL,
  `hargaPerJam` decimal(12,2) NOT NULL,
  `status` enum('Tersedia','Dipakai','Maintenance') NOT NULL DEFAULT 'Tersedia',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `computers`
--

INSERT INTO `computers` (`id`, `nomor`, `kategori`, `spesifikasi`, `hargaPerJam`, `status`, `created_at`) VALUES
(1, 'REG-01', 'Reguler', 'PC Reguler - Intel i3/i5, RAM 8GB', 4000.00, 'Dipakai', '2026-06-25 04:20:20'),
(2, 'REG-02', 'Reguler', 'PC Reguler - Intel i3/i5, RAM 8GB', 4000.00, 'Dipakai', '2026-06-25 04:20:20'),
(3, 'REG-03', 'Reguler', 'PC Reguler - Intel i3/i5, RAM 8GB', 4000.00, 'Dipakai', '2026-06-25 04:20:20'),
(4, 'REG-04', 'Reguler', 'PC Reguler - Intel i3/i5, RAM 8GB', 4000.00, 'Dipakai', '2026-06-25 04:20:20'),
(5, 'REG-05', 'Reguler', 'PC Reguler - Intel i3/i5, RAM 8GB', 4000.00, 'Tersedia', '2026-06-25 04:20:20'),
(6, 'REG-06', 'Reguler', 'PC Reguler - Intel i3/i5, RAM 8GB', 4000.00, 'Tersedia', '2026-06-25 04:20:20'),
(7, 'REG-07', 'Reguler', 'PC Reguler - Intel i3/i5, RAM 8GB', 4000.00, 'Tersedia', '2026-06-25 04:20:20'),
(8, 'REG-08', 'Reguler', 'PC Reguler - Intel i3/i5, RAM 8GB', 4000.00, 'Tersedia', '2026-06-25 04:20:20'),
(9, 'REG-09', 'Reguler', 'PC Reguler - Intel i3/i5, RAM 8GB', 4000.00, 'Tersedia', '2026-06-25 04:20:20'),
(10, 'REG-10', 'Reguler', 'PC Reguler - Intel i3/i5, RAM 8GB', 4000.00, 'Tersedia', '2026-06-25 04:20:20'),
(11, 'VIP-01', 'VIP', 'PC VIP - Intel i5/Ryzen 5, RAM 16GB', 6000.00, 'Tersedia', '2026-06-25 04:20:20'),
(12, 'VIP-02', 'VIP', 'PC VIP - Intel i5/Ryzen 5, RAM 16GB', 6000.00, 'Tersedia', '2026-06-25 04:20:20'),
(13, 'VIP-03', 'VIP', 'PC VIP - Intel i5/Ryzen 5, RAM 16GB', 6000.00, 'Tersedia', '2026-06-25 04:20:20'),
(14, 'VIP-04', 'VIP', 'PC VIP - Intel i5/Ryzen 5, RAM 16GB', 6000.00, 'Tersedia', '2026-06-25 04:20:20'),
(15, 'VIP-05', 'VIP', 'PC VIP - Intel i5/Ryzen 5, RAM 16GB', 6000.00, 'Tersedia', '2026-06-25 04:20:20'),
(16, 'SVIP-01', 'SVIP', 'PC SVIP - Intel i7/Ryzen 7, RAM 16GB, VGA Gaming', 10000.00, 'Dipakai', '2026-06-25 04:20:20'),
(17, 'SVIP-02', 'SVIP', 'PC SVIP - Intel i7/Ryzen 7, RAM 16GB, VGA Gaming', 10000.00, 'Tersedia', '2026-06-25 04:20:20'),
(18, 'SVIP-03', 'SVIP', 'PC SVIP - Intel i7/Ryzen 7, RAM 16GB, VGA Gaming', 10000.00, 'Tersedia', '2026-06-25 04:20:20'),
(19, 'SVIP-04', 'SVIP', 'PC SVIP - Intel i7/Ryzen 7, RAM 16GB, VGA Gaming', 10000.00, 'Tersedia', '2026-06-25 04:20:20'),
(20, 'SVIP-05', 'SVIP', 'PC SVIP - Intel i7/Ryzen 7, RAM 16GB, VGA Gaming', 10000.00, 'Tersedia', '2026-06-25 04:20:20'),
(22, 'SVIP-06', 'SVIP', 'PC SVIP - Intel i7/Ryzen 7, RAM 16GB, VGA Gaming', 10000.00, 'Tersedia', '2026-06-25 08:36:28'),
(23, 'VIP-06', 'VIP', 'PC VIP - Intel i5/Ryzen 5, RAM 16GB', 6000.00, 'Tersedia', '2026-06-25 08:36:44');

-- --------------------------------------------------------

--
-- Struktur dari tabel `sessions`
--

CREATE TABLE `sessions` (
  `id` int(11) NOT NULL,
  `bookingId` int(11) DEFAULT NULL,
  `userId` int(11) NOT NULL,
  `computerId` int(11) NOT NULL,
  `nomorKomputer` varchar(20) NOT NULL,
  `kategori` varchar(20) NOT NULL,
  `namaPelanggan` varchar(100) NOT NULL,
  `startTime` varchar(50) NOT NULL,
  `endTime` varchar(50) DEFAULT NULL,
  `durasiPaketMenit` int(11) DEFAULT 0,
  `durasiMenit` int(11) DEFAULT 0,
  `totalHarga` decimal(12,2) DEFAULT 0.00,
  `status` enum('Aktif','Selesai') NOT NULL DEFAULT 'Aktif',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `sessions`
--

INSERT INTO `sessions` (`id`, `bookingId`, `userId`, `computerId`, `nomorKomputer`, `kategori`, `namaPelanggan`, `startTime`, `endTime`, `durasiPaketMenit`, `durasiMenit`, `totalHarga`, `status`, `created_at`) VALUES
(1, 3, 3, 12, 'VIP-02', 'VIP', 'abe', '2026-06-25 07:14:48', '2026-06-25 14:10:55', 60, 417, 41700.00, 'Selesai', '2026-06-25 05:14:48'),
(2, NULL, 4, 2, 'REG-02', 'Reguler', 'ica', '2026-06-25 08:55:19', '2026-06-25 14:10:55', 120, 316, 21066.67, 'Selesai', '2026-06-25 06:55:19'),
(3, 4, 15, 3, 'REG-03', 'Reguler', 'riki', '2026-06-25 08:57:19', '2026-06-25 14:10:56', 120, 314, 20933.33, 'Selesai', '2026-06-25 06:57:19'),
(4, NULL, 15, 2, 'REG-02', 'Reguler', 'riki', '2026-06-25 14:11:17', '2026-06-25 09:52:27', 60, 1, 4000.00, 'Selesai', '2026-06-25 07:11:17'),
(5, NULL, 16, 1, 'REG-01', 'Reguler', 'rey', '2026-06-25 15:05:16', NULL, 60, 0, 0.00, 'Aktif', '2026-06-25 08:05:16'),
(6, NULL, 4, 2, 'REG-02', 'Reguler', 'ica', '2026-06-25 15:05:28', NULL, 60, 0, 0.00, 'Aktif', '2026-06-25 08:05:28'),
(7, NULL, 3, 3, 'REG-03', 'Reguler', 'abe', '2026-06-25 15:05:42', NULL, 60, 0, 0.00, 'Aktif', '2026-06-25 08:05:42'),
(8, NULL, 15, 4, 'REG-04', 'Reguler', 'riki', '2026-06-25 15:05:50', NULL, 60, 0, 0.00, 'Aktif', '2026-06-25 08:05:50'),
(9, NULL, 3, 16, 'SVIP-01', 'SVIP', 'abe', '2026-06-25 15:34:59', NULL, 60, 0, 0.00, 'Aktif', '2026-06-25 08:34:59');

-- --------------------------------------------------------

--
-- Struktur dari tabel `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(100) NOT NULL,
  `role` enum('admin','operator','member') DEFAULT 'member',
  `phone` varchar(20) DEFAULT '',
  `saldo` decimal(12,2) DEFAULT 0.00,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `users`
--

INSERT INTO `users` (`id`, `name`, `username`, `password`, `role`, `phone`, `saldo`, `created_at`) VALUES
(1, 'Admin F-Net', 'admin', 'admin123', 'admin', '', 0.00, '2026-06-25 02:06:44'),
(3, 'abe', 'abe', '1234', 'member', '085319558384', 0.00, '2026-06-25 02:31:11'),
(4, 'ica', 'ica', '1234', 'member', '085319558384', 0.00, '2026-06-25 04:43:14'),
(15, 'riki', 'riki12', '1234', 'member', '084513956745', 0.00, '2026-06-25 06:56:32'),
(16, 'rey', 'rey01', '1234', 'member', '', 0.00, '2026-06-25 07:26:14');

--
-- Indexes for dumped tables
--

--
-- Indeks untuk tabel `bookings`
--
ALTER TABLE `bookings`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `computers`
--
ALTER TABLE `computers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `nomor` (`nomor`);

--
-- Indeks untuk tabel `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- AUTO_INCREMENT untuk tabel yang dibuang
--

--
-- AUTO_INCREMENT untuk tabel `bookings`
--
ALTER TABLE `bookings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT untuk tabel `computers`
--
ALTER TABLE `computers`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=24;

--
-- AUTO_INCREMENT untuk tabel `sessions`
--
ALTER TABLE `sessions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT untuk tabel `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

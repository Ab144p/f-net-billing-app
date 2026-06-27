<?php
require_once "db_connect.php";

$stmt = $conn->prepare("
    SELECT id, userId, namaMember, computerId, nomorKomputer, kategori, durasiJam, totalHarga, tanggal, status
    FROM bookings
    ORDER BY
      CASE status
        WHEN 'Menunggu' THEN 1
        WHEN 'Disetujui' THEN 2
        WHEN 'Selesai' THEN 3
        WHEN 'Ditolak' THEN 4
        ELSE 5
      END,
      id DESC
");

$stmt->execute();
$bookings = $stmt->fetchAll(PDO::FETCH_ASSOC);

echo json_encode([
    "success" => true,
    "bookings" => $bookings
]);
?>
<?php
require_once "db_connect.php";

$userId = $_GET["userId"] ?? 0;

if ($userId <= 0) {
    echo json_encode([
        "success" => false,
        "message" => "User ID tidak valid.",
        "bookings" => []
    ]);
    exit;
}

$stmt = $conn->prepare("
    SELECT id, userId, namaMember, computerId, nomorKomputer, kategori, durasiJam, totalHarga, tanggal, status
    FROM bookings
    WHERE userId = ?
    ORDER BY id DESC
");

$stmt->execute([$userId]);
$bookings = $stmt->fetchAll(PDO::FETCH_ASSOC);

echo json_encode([
    "success" => true,
    "bookings" => $bookings
]);
?>
<?php
require_once "db_connect.php";

$data = json_decode(file_get_contents("php://input"), true);

$id = $data["id"] ?? 0;
$status = trim($data["status"] ?? "");

$allowedStatus = ["Menunggu", "Disetujui", "Ditolak", "Selesai"];

if ($id <= 0 || !in_array($status, $allowedStatus)) {
    echo json_encode([
        "success" => false,
        "message" => "Data status booking tidak valid."
    ]);
    exit;
}

$stmt = $conn->prepare("UPDATE bookings SET status = ? WHERE id = ?");
$success = $stmt->execute([$status, $id]);

echo json_encode([
    "success" => $success,
    "message" => $success ? "Status booking berhasil diupdate." : "Gagal update status booking."
]);
?>
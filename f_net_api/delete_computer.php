<?php
require_once "db_connect.php";

$data = json_decode(file_get_contents("php://input"), true);

$id = $data["id"] ?? 0;

if ($id <= 0) {
    echo json_encode([
        "success" => false,
        "message" => "ID PC tidak valid."
    ]);
    exit;
}

$stmt = $conn->prepare("DELETE FROM computers WHERE id = ?");
$success = $stmt->execute([$id]);

echo json_encode([
    "success" => $success,
    "message" => $success ? "PC berhasil dihapus." : "Gagal hapus PC."
]);
?>
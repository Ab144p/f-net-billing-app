<?php
require_once "db_connect.php";

$data = json_decode(file_get_contents("php://input"), true);

$id = $data["id"] ?? 0;
$status = trim($data["status"] ?? "");

if ($id <= 0 || $status === "") {
    echo json_encode([
        "success" => false,
        "message" => "ID dan status wajib diisi."
    ]);
    exit;
}

$stmt = $conn->prepare("UPDATE computers SET status = ? WHERE id = ?");
$success = $stmt->execute([$status, $id]);

echo json_encode([
    "success" => $success,
    "message" => $success ? "Status PC berhasil diupdate." : "Gagal update status PC."
]);
?>
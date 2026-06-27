<?php
require_once "db_connect.php";

header("Content-Type: application/json; charset=UTF-8");

$data = json_decode(file_get_contents("php://input"), true);
$id = $data["id"] ?? 0;

if ($id <= 0) {
    echo json_encode([
        "success" => false,
        "message" => "ID riwayat tidak valid."
    ]);
    exit;
}

try {
    $stmt = $conn->prepare("
        DELETE FROM sessions
        WHERE id = ? AND status = 'Selesai'
    ");
    $stmt->execute([$id]);

    if ($stmt->rowCount() > 0) {
        echo json_encode([
            "success" => true,
            "message" => "Riwayat billing berhasil dihapus."
        ]);
    } else {
        echo json_encode([
            "success" => false,
            "message" => "Riwayat tidak ditemukan atau masih aktif."
        ]);
    }
} catch (Exception $e) {
    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}
?>
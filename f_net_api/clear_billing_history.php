<?php
require_once "db_connect.php";

header("Content-Type: application/json; charset=UTF-8");

try {
    $stmt = $conn->prepare("
        DELETE FROM sessions
        WHERE status = 'Selesai'
    ");
    $stmt->execute();

    echo json_encode([
        "success" => true,
        "message" => "Semua riwayat billing berhasil dihapus."
    ]);
} catch (Exception $e) {
    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}
?>
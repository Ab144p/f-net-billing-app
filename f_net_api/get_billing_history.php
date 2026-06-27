<?php
require_once "db_connect.php";

header("Content-Type: application/json; charset=UTF-8");

try {
    $stmt = $conn->prepare("
        SELECT 
            id, 
            bookingId, 
            userId, 
            computerId, 
            nomorKomputer, 
            kategori, 
            namaPelanggan,
            startTime, 
            endTime, 
            durasiPaketMenit, 
            durasiMenit, 
            totalHarga, 
            status
        FROM sessions
        WHERE status = 'Selesai'
        ORDER BY endTime DESC, id DESC
    ");

    $stmt->execute();
    $history = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        "success" => true,
        "history" => $history
    ]);
} catch (Exception $e) {
    echo json_encode([
        "success" => false,
        "message" => $e->getMessage(),
        "history" => []
    ]);
}
?>
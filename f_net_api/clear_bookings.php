<?php
require_once "db_connect.php";

header("Content-Type: application/json; charset=UTF-8");

try {
    $conn->beginTransaction();

    $updateSession = $conn->prepare("
        UPDATE sessions
        SET bookingId = 0
        WHERE status <> 'Aktif'
    ");
    $updateSession->execute();

    $deleteBookings = $conn->prepare("
        DELETE FROM bookings
        WHERE id NOT IN (
            SELECT bookingId
            FROM sessions
            WHERE status = 'Aktif' AND bookingId IS NOT NULL AND bookingId <> 0
        )
    ");
    $deleteBookings->execute();

    $conn->commit();

    echo json_encode([
        "success" => true,
        "message" => "Semua booking yang tidak aktif berhasil dihapus."
    ]);
} catch (Exception $e) {
    if ($conn->inTransaction()) {
        $conn->rollBack();
    }

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}
?>
<?php
require_once "db_connect.php";

header("Content-Type: application/json; charset=UTF-8");

$data = json_decode(file_get_contents("php://input"), true);
$id = $data["id"] ?? 0;

if ($id <= 0) {
    echo json_encode([
        "success" => false,
        "message" => "ID booking tidak valid."
    ]);
    exit;
}

try {
    $conn->beginTransaction();

    $checkActive = $conn->prepare("
        SELECT id
        FROM sessions
        WHERE bookingId = ? AND status = 'Aktif'
        LIMIT 1
    ");
    $checkActive->execute([$id]);
    $activeSession = $checkActive->fetch(PDO::FETCH_ASSOC);

    if ($activeSession) {
        throw new Exception("Booking tidak bisa dihapus karena sesi masih aktif.");
    }

    $updateSession = $conn->prepare("
        UPDATE sessions
        SET bookingId = 0
        WHERE bookingId = ? AND status <> 'Aktif'
    ");
    $updateSession->execute([$id]);

    $deleteBooking = $conn->prepare("
        DELETE FROM bookings
        WHERE id = ?
    ");
    $deleteBooking->execute([$id]);

    if ($deleteBooking->rowCount() <= 0) {
        throw new Exception("Booking tidak ditemukan.");
    }

    $conn->commit();

    echo json_encode([
        "success" => true,
        "message" => "Booking berhasil dihapus."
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
<?php
require_once "db_connect.php";

header("Content-Type: application/json; charset=UTF-8");

$data = json_decode(file_get_contents("php://input"), true);
$id = $data["id"] ?? 0;

if ($id <= 0) {
    echo json_encode([
        "success" => false,
        "message" => "ID member tidak valid."
    ]);
    exit;
}

try {
    $conn->beginTransaction();

    $checkActive = $conn->prepare("
        SELECT id
        FROM sessions
        WHERE userId = ? AND status = 'Aktif'
        LIMIT 1
    ");
    $checkActive->execute([$id]);

    if ($checkActive->fetch(PDO::FETCH_ASSOC)) {
        throw new Exception("Member tidak bisa dihapus karena masih punya sesi aktif.");
    }

    $deleteBookings = $conn->prepare("
        DELETE FROM bookings
        WHERE userId = ?
    ");
    $deleteBookings->execute([$id]);

    $updateSessions = $conn->prepare("
        UPDATE sessions
        SET userId = 0
        WHERE userId = ? AND status <> 'Aktif'
    ");
    $updateSessions->execute([$id]);

    $deleteUser = $conn->prepare("
        DELETE FROM users
        WHERE id = ? AND role = 'member'
    ");
    $deleteUser->execute([$id]);

    if ($deleteUser->rowCount() <= 0) {
        throw new Exception("Member tidak ditemukan.");
    }

    $conn->commit();

    echo json_encode([
        "success" => true,
        "message" => "Member berhasil dihapus."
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
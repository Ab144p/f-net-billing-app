<?php
date_default_timezone_set("Asia/Jakarta");

require_once "db_connect.php";

header("Content-Type: application/json; charset=UTF-8");

$data = json_decode(file_get_contents("php://input"), true);

$sessionId = $data["sessionId"] ?? 0;
$computerId = $data["computerId"] ?? 0;
$hargaPerJam = $data["hargaPerJam"] ?? 0;

if ($sessionId <= 0 || $computerId <= 0 || $hargaPerJam <= 0) {
    echo json_encode([
        "success" => false,
        "message" => "Data stop billing tidak lengkap."
    ]);
    exit;
}

try {
    $conn->beginTransaction();

    $stmt = $conn->prepare("
        SELECT *
        FROM sessions
        WHERE id = ? AND status = 'Aktif'
        LIMIT 1
    ");
    $stmt->execute([$sessionId]);
    $session = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$session) {
        throw new Exception("Sesi billing tidak ditemukan.");
    }

    $timezone = new DateTimeZone("Asia/Jakarta");

    $start = new DateTime($session["startTime"], $timezone);
    $end = new DateTime("now", $timezone);

    $seconds = $end->getTimestamp() - $start->getTimestamp();
    $durasiMenit = (int) ceil($seconds / 60);

    if ($durasiMenit <= 0) {
        $durasiMenit = 1;
    }

    $paketMenit = (int) $session["durasiPaketMenit"];
    $menitTagihan = $durasiMenit > $paketMenit ? $durasiMenit : $paketMenit;
    $totalHarga = ($hargaPerJam / 60) * $menitTagihan;

    $endTime = $end->format("Y-m-d H:i:s");

    $updateSession = $conn->prepare("
        UPDATE sessions
        SET 
            endTime = ?, 
            durasiMenit = ?, 
            totalHarga = ?, 
            status = 'Selesai'
        WHERE id = ?
    ");

    $updateSession->execute([
        $endTime,
        $durasiMenit,
        $totalHarga,
        $sessionId
    ]);

    $updatePc = $conn->prepare("
        UPDATE computers 
        SET status = 'Tersedia' 
        WHERE id = ?
    ");
    $updatePc->execute([$computerId]);

    if ($session["bookingId"] !== null && $session["bookingId"] != 0) {
        $updateBooking = $conn->prepare("
            UPDATE bookings 
            SET status = 'Selesai' 
            WHERE id = ?
        ");
        $updateBooking->execute([$session["bookingId"]]);
    }

    $conn->commit();

    echo json_encode([
        "success" => true,
        "message" => "Billing berhasil dihentikan.",
        "data" => [
            "bookingId" => $session["bookingId"],
            "durasiMenit" => $durasiMenit,
            "durasiTagihanMenit" => $menitTagihan,
            "totalHarga" => $totalHarga,
            "endTime" => $endTime
        ]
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
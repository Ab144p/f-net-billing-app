<?php
require_once "db_connect.php";
require_once "auto_close_expired_sessions.php";

autoCloseExpiredSessions($conn);

$data = json_decode(file_get_contents("php://input"), true);

$bookingId = $data["bookingId"] ?? null;
$userId = $data["userId"] ?? 0;
$computerId = $data["computerId"] ?? 0;
$nomorKomputer = trim($data["nomorKomputer"] ?? "");
$kategori = trim($data["kategori"] ?? "");
$namaMember = trim($data["namaMember"] ?? "");
$durasiJam = $data["durasiJam"] ?? 0;

if ($bookingId === "" || $bookingId === 0 || $bookingId === "0") {
    $bookingId = null;
}

if (
    $userId <= 0 ||
    $computerId <= 0 ||
    $nomorKomputer === "" ||
    $kategori === "" ||
    $namaMember === "" ||
    $durasiJam <= 0
) {
    echo json_encode([
        "success" => false,
        "message" => "Data billing tidak lengkap."
    ]);
    exit;
}

try {
    $conn->beginTransaction();

    $checkSession = $conn->prepare("
        SELECT id 
        FROM sessions
        WHERE computerId = ? AND status = 'Aktif'
        LIMIT 1
    ");
    $checkSession->execute([$computerId]);

    if ($checkSession->rowCount() > 0) {
        throw new Exception("PC sedang dipakai.");
    }

    $checkPc = $conn->prepare("
        SELECT id, status 
        FROM computers
        WHERE id = ?
        LIMIT 1
    ");
    $checkPc->execute([$computerId]);
    $pc = $checkPc->fetch(PDO::FETCH_ASSOC);

    if (!$pc) {
        throw new Exception("PC tidak ditemukan.");
    }

    if ($pc["status"] !== "Tersedia") {
        throw new Exception("PC tidak tersedia.");
    }

    if ($bookingId !== null) {
        $checkBooking = $conn->prepare("
            SELECT id, status 
            FROM bookings
            WHERE id = ?
            LIMIT 1
        ");
        $checkBooking->execute([$bookingId]);
        $booking = $checkBooking->fetch(PDO::FETCH_ASSOC);

        if (!$booking) {
            throw new Exception("Booking tidak ditemukan.");
        }

        if ($booking["status"] !== "Menunggu") {
            throw new Exception("Booking sudah diproses.");
        }
    }

    $durasiPaketMenit = $durasiJam * 60;
    $startTime = date("Y-m-d H:i:s");

    $insert = $conn->prepare("
        INSERT INTO sessions
        (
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
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, NULL, ?, 0, 0, 'Aktif')
    ");

    $insert->execute([
        $bookingId,
        $userId,
        $computerId,
        $nomorKomputer,
        $kategori,
        $namaMember,
        $startTime,
        $durasiPaketMenit
    ]);

    $sessionId = $conn->lastInsertId();

    $updatePc = $conn->prepare("
        UPDATE computers 
        SET status = 'Dipakai' 
        WHERE id = ?
    ");
    $updatePc->execute([$computerId]);

    if ($bookingId !== null) {
        $updateBooking = $conn->prepare("
            UPDATE bookings 
            SET status = 'Disetujui' 
            WHERE id = ?
        ");
        $updateBooking->execute([$bookingId]);
    }

    $conn->commit();

    echo json_encode([
        "success" => true,
        "message" => "Billing berhasil dimulai.",
        "sessionId" => $sessionId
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
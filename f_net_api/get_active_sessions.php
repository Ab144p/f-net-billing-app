<?php
require_once "db_connect.php";
require_once "auto_close_expired_sessions.php";

autoCloseExpiredSessions($conn);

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
    WHERE status = 'Aktif'
    ORDER BY id DESC
");

$stmt->execute();
$sessions = $stmt->fetchAll(PDO::FETCH_ASSOC);

echo json_encode([
    "success" => true,
    "sessions" => $sessions
]);
?>
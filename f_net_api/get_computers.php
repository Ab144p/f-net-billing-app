<?php
require_once "db_connect.php";
require_once "auto_close_expired_sessions.php";

autoCloseExpiredSessions($conn);

$stmt = $conn->prepare("
    SELECT id, nomor, kategori, spesifikasi, hargaPerJam, status
    FROM computers
    ORDER BY 
      CASE kategori
        WHEN 'Reguler' THEN 1
        WHEN 'VIP' THEN 2
        WHEN 'SVIP' THEN 3
        ELSE 4
      END,
      nomor ASC
");

$stmt->execute();
$computers = $stmt->fetchAll(PDO::FETCH_ASSOC);

echo json_encode([
    "success" => true,
    "computers" => $computers
]);
?>
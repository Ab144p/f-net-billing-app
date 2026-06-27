<?php
require_once "db_connect.php";

$data = json_decode(file_get_contents("php://input"), true);

$userId = $data["userId"] ?? 0;
$namaMember = trim($data["namaMember"] ?? "");
$computerId = $data["computerId"] ?? 0;
$nomorKomputer = trim($data["nomorKomputer"] ?? "");
$kategori = trim($data["kategori"] ?? "");
$durasiJam = $data["durasiJam"] ?? 0;
$hargaPerJam = $data["hargaPerJam"] ?? 0;

if ($userId <= 0 || $namaMember === "" || $computerId <= 0 || $nomorKomputer === "" || $kategori === "" || $durasiJam <= 0 || $hargaPerJam <= 0) {
    echo json_encode([
        "success" => false,
        "message" => "Data booking tidak lengkap."
    ]);
    exit;
}

$checkPc = $conn->prepare("SELECT status FROM computers WHERE id = ? LIMIT 1");
$checkPc->execute([$computerId]);
$pc = $checkPc->fetch(PDO::FETCH_ASSOC);

if (!$pc) {
    echo json_encode([
        "success" => false,
        "message" => "PC tidak ditemukan."
    ]);
    exit;
}

if ($pc["status"] !== "Tersedia") {
    echo json_encode([
        "success" => false,
        "message" => "PC tidak tersedia."
    ]);
    exit;
}

$checkBooking = $conn->prepare("
    SELECT id FROM bookings 
    WHERE computerId = ? AND status = 'Menunggu'
    LIMIT 1
");
$checkBooking->execute([$computerId]);

if ($checkBooking->rowCount() > 0) {
    echo json_encode([
        "success" => false,
        "message" => "PC ini sudah ada permintaan booking."
    ]);
    exit;
}

$totalHarga = $hargaPerJam * $durasiJam;
$tanggal = date("Y-m-d H:i:s");

$stmt = $conn->prepare("
    INSERT INTO bookings 
    (userId, namaMember, computerId, nomorKomputer, kategori, durasiJam, totalHarga, tanggal, status)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'Menunggu')
");

$success = $stmt->execute([
    $userId,
    $namaMember,
    $computerId,
    $nomorKomputer,
    $kategori,
    $durasiJam,
    $totalHarga,
    $tanggal
]);

echo json_encode([
    "success" => $success,
    "message" => $success ? "Booking berhasil dikirim." : "Booking gagal."
]);
?>
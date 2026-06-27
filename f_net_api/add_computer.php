<?php
require_once "db_connect.php";

$data = json_decode(file_get_contents("php://input"), true);

$nomor = trim($data["nomor"] ?? "");
$kategori = trim($data["kategori"] ?? "Reguler");
$spesifikasi = trim($data["spesifikasi"] ?? "");
$hargaPerJam = $data["hargaPerJam"] ?? 0;
$status = trim($data["status"] ?? "Tersedia");

if ($nomor === "" || $spesifikasi === "" || $hargaPerJam <= 0) {
    echo json_encode([
        "success" => false,
        "message" => "Nomor, spesifikasi, dan harga wajib diisi."
    ]);
    exit;
}

try {
    $stmt = $conn->prepare("
        INSERT INTO computers (nomor, kategori, spesifikasi, hargaPerJam, status)
        VALUES (?, ?, ?, ?, ?)
    ");

    $success = $stmt->execute([
        $nomor,
        $kategori,
        $spesifikasi,
        $hargaPerJam,
        $status
    ]);

    echo json_encode([
        "success" => $success,
        "message" => $success ? "PC berhasil ditambahkan." : "Gagal menambahkan PC."
    ]);
} catch (PDOException $e) {
    echo json_encode([
        "success" => false,
        "message" => "Gagal: " . $e->getMessage()
    ]);
}
?>
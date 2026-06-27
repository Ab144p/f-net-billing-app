<?php
require_once "db_connect.php";

$data = json_decode(file_get_contents("php://input"), true);

$id = $data["id"] ?? 0;
$nomor = trim($data["nomor"] ?? "");
$kategori = trim($data["kategori"] ?? "Reguler");
$spesifikasi = trim($data["spesifikasi"] ?? "");
$hargaPerJam = $data["hargaPerJam"] ?? 0;
$status = trim($data["status"] ?? "Tersedia");

if ($id <= 0 || $nomor === "" || $spesifikasi === "" || $hargaPerJam <= 0) {
    echo json_encode([
        "success" => false,
        "message" => "Data PC tidak lengkap."
    ]);
    exit;
}

try {
    $stmt = $conn->prepare("
        UPDATE computers
        SET nomor = ?, kategori = ?, spesifikasi = ?, hargaPerJam = ?, status = ?
        WHERE id = ?
    ");

    $success = $stmt->execute([
        $nomor,
        $kategori,
        $spesifikasi,
        $hargaPerJam,
        $status,
        $id
    ]);

    echo json_encode([
        "success" => $success,
        "message" => $success ? "PC berhasil diupdate." : "Gagal update PC."
    ]);
} catch (PDOException $e) {
    echo json_encode([
        "success" => false,
        "message" => "Gagal: " . $e->getMessage()
    ]);
}
?>
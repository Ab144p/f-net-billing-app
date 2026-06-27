<?php
require_once "db_connect.php";

$data = json_decode(file_get_contents("php://input"), true);

$name = trim($data["name"] ?? "");
$username = trim($data["username"] ?? "");
$password = trim($data["password"] ?? "");
$phone = trim($data["phone"] ?? "");

if ($name === "" || $username === "" || $password === "") {
    echo json_encode([
        "success" => false,
        "message" => "Nama, username, dan password wajib diisi."
    ]);
    exit;
}

$check = $conn->prepare("SELECT id FROM users WHERE username = ? LIMIT 1");
$check->execute([$username]);

if ($check->rowCount() > 0) {
    echo json_encode([
        "success" => false,
        "message" => "Username sudah digunakan."
    ]);
    exit;
}

$stmt = $conn->prepare("
    INSERT INTO users (name, username, password, role, phone, saldo)
    VALUES (?, ?, ?, 'member', ?, 0)
");

$success = $stmt->execute([$name, $username, $password, $phone]);

echo json_encode([
    "success" => $success,
    "message" => $success ? "Register berhasil." : "Register gagal."
]);
?>
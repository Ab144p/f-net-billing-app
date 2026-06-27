<?php
require_once "db_connect.php";

$data = json_decode(file_get_contents("php://input"), true);

$username = trim($data["username"] ?? "");
$password = trim($data["password"] ?? "");

if ($username === "" || $password === "") {
    echo json_encode([
        "success" => false,
        "message" => "Username dan password wajib diisi."
    ]);
    exit;
}

$stmt = $conn->prepare("
    SELECT id, name, username, role, phone, saldo 
    FROM users 
    WHERE username = ? AND password = ?
    LIMIT 1
");

$stmt->execute([$username, $password]);
$user = $stmt->fetch(PDO::FETCH_ASSOC);

if ($user) {
    echo json_encode([
        "success" => true,
        "message" => "Login berhasil.",
        "user" => $user
    ]);
} else {
    echo json_encode([
        "success" => false,
        "message" => "Username atau password salah."
    ]);
}
?>
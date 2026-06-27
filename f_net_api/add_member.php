<?php
require_once "db_connect.php";

header("Content-Type: application/json; charset=UTF-8");

$data = json_decode(file_get_contents("php://input"), true);

$name = trim($data["name"] ?? "");
$username = trim($data["username"] ?? "");
$password = trim($data["password"] ?? "");
$phone = trim($data["phone"] ?? "");

if ($name === "" || $username === "" || $password === "" || $phone === "") {
    echo json_encode([
        "success" => false,
        "message" => "Nama, username, password, dan no HP wajib diisi."
    ]);
    exit;
}

try {
    $check = $conn->prepare("
        SELECT id
        FROM users
        WHERE username = ?
        LIMIT 1
    ");
    $check->execute([$username]);

    if ($check->fetch(PDO::FETCH_ASSOC)) {
        echo json_encode([
            "success" => false,
            "message" => "Username sudah digunakan."
        ]);
        exit;
    }

    $stmt = $conn->prepare("
        INSERT INTO users (name, username, password, role, phone)
        VALUES (?, ?, ?, 'member', ?)
    ");

    $stmt->execute([
        $name,
        $username,
        $password,
        $phone
    ]);

    echo json_encode([
        "success" => true,
        "message" => "Member berhasil ditambahkan."
    ]);
} catch (Exception $e) {
    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}
?>
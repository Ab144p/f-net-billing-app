<?php
require_once "db_connect.php";

header("Content-Type: application/json; charset=UTF-8");

$data = json_decode(file_get_contents("php://input"), true);

$id = $data["id"] ?? 0;
$name = trim($data["name"] ?? "");
$username = trim($data["username"] ?? "");
$password = trim($data["password"] ?? "");
$phone = trim($data["phone"] ?? "");

if ($id <= 0 || $name === "" || $username === "" || $phone === "") {
    echo json_encode([
        "success" => false,
        "message" => "Data member tidak lengkap."
    ]);
    exit;
}

try {
    $check = $conn->prepare("
        SELECT id
        FROM users
        WHERE username = ? AND id <> ?
        LIMIT 1
    ");
    $check->execute([$username, $id]);

    if ($check->fetch(PDO::FETCH_ASSOC)) {
        echo json_encode([
            "success" => false,
            "message" => "Username sudah digunakan member lain."
        ]);
        exit;
    }

    if ($password !== "") {
        $stmt = $conn->prepare("
            UPDATE users
            SET name = ?, username = ?, password = ?, phone = ?
            WHERE id = ? AND role = 'member'
        ");

        $stmt->execute([
            $name,
            $username,
            $password,
            $phone,
            $id
        ]);
    } else {
        $stmt = $conn->prepare("
            UPDATE users
            SET name = ?, username = ?, phone = ?
            WHERE id = ? AND role = 'member'
        ");

        $stmt->execute([
            $name,
            $username,
            $phone,
            $id
        ]);
    }

    echo json_encode([
        "success" => true,
        "message" => "Member berhasil diperbarui."
    ]);
} catch (Exception $e) {
    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}
?>
<?php
require_once "db_connect.php";

header("Content-Type: application/json; charset=UTF-8");

try {
    $stmt = $conn->prepare("
        SELECT id, name, username, role, phone
        FROM users
        WHERE role = 'member'
        ORDER BY name ASC
    ");

    $stmt->execute();
    $members = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        "success" => true,
        "members" => $members
    ]);
} catch (Exception $e) {
    echo json_encode([
        "success" => false,
        "message" => $e->getMessage(),
        "members" => []
    ]);
}
?>
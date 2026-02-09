<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

$conn = getDBConnection();

try {
    $result = $conn->query("SELECT id, name, email, phone, username, address, is_active, created_at FROM users ORDER BY created_at DESC");
    $users = [];
    
    while ($row = $result->fetch_assoc()) {
        $users[] = [
            'id' => (string)$row['id'],
            'name' => $row['name'],
            'email' => $row['email'],
            'phoneNumber' => $row['phone'],
            'username' => $row['username'],
            'address' => $row['address'],
            'isActive' => (bool)$row['is_active'],
            'createdAt' => $row['created_at']
        ];
    }
    
    $conn->close();
    sendJSONResponse(true, 'Users retrieved successfully', $users, 200);
    
} catch (Exception $e) {
    error_log("Error fetching users: " . $e->getMessage());
    $conn->close();
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}
?>

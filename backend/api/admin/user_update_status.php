<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

// Get JSON input
$input = json_decode(file_get_contents('php://input'), true);

// Validate required fields
if (empty($input['user_id']) || !isset($input['is_active'])) {
    sendJSONResponse(false, 'User ID and status are required', null, 400);
}

$userId = (int)$input['user_id'];
$isActive = (int)$input['is_active']; // 0 or 1

// Get database connection
$conn = getDBConnection();

// Update user status
$stmt = $conn->prepare("UPDATE users SET is_active = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?");
if (!$stmt) {
    error_log("Database prepare error: " . $conn->error);
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}

$stmt->bind_param("ii", $isActive, $userId);

if ($stmt->execute()) {
    // Fetch updated user
    $result = $conn->query("SELECT id, name, email, phone, username, address, is_active, created_at FROM users WHERE id = $userId");
    $user = $result->fetch_assoc();
    
    if ($user) {
        $userData = [
            'id' => (string)$user['id'],
            'name' => $user['name'],
            'email' => $user['email'],
            'phoneNumber' => $user['phone'],
            'username' => $user['username'],
            'address' => $user['address'],
            'isActive' => (bool)$user['is_active'],
            'createdAt' => $user['created_at']
        ];
        
        $stmt->close();
        $conn->close();
        sendJSONResponse(true, 'User status updated successfully', $userData, 200);
    } else {
        $stmt->close();
        $conn->close();
        sendJSONResponse(false, 'User not found', null, 404);
    }
} else {
    error_log("Database update error: " . $stmt->error);
    $stmt->close();
    $conn->close();
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}
?>

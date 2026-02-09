<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

// Get user ID from query parameter (in a real app, you'd get this from JWT/session)
// For now, we'll get it from the request
$userId = isset($_GET['user_id']) ? intval($_GET['user_id']) : null;

if (!$userId) {
    sendJSONResponse(false, 'User ID is required', null, 400);
}

$conn = getDBConnection();

// Get user by ID
$stmt = $conn->prepare("SELECT id, name, email, phone, username, address, created_at FROM users WHERE id = ?");
if (!$stmt) {
    error_log("Database prepare error: " . $conn->error);
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}

$stmt->bind_param("i", $userId);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 0) {
    $stmt->close();
    $conn->close();
    sendJSONResponse(false, 'User not found', null, 404);
}

$user = $result->fetch_assoc();
$stmt->close();
$conn->close();

// Format response data (without password)
$userData = [
    'id' => (string)$user['id'],
    'name' => $user['name'],
    'email' => $user['email'],
    'phoneNumber' => $user['phone'],
    'username' => $user['username'],
    'address' => $user['address'],
    'created_at' => $user['created_at'],
];

sendJSONResponse(true, 'User retrieved successfully', $userData, 200);
?>

<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

// Get JSON input
$input = json_decode(file_get_contents('php://input'), true);

// Validate required fields
if (empty($input['user_id'])) {
    sendJSONResponse(false, 'User ID is required', null, 400);
}

$userId = (int)$input['user_id'];

// Get database connection
$conn = getDBConnection();

// Check if user exists
$stmt = $conn->prepare("SELECT id FROM users WHERE id = ?");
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

$stmt->close();

// Delete user (CASCADE will delete associated tasks)
$stmt = $conn->prepare("DELETE FROM users WHERE id = ?");
if (!$stmt) {
    error_log("Database prepare error: " . $conn->error);
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}

$stmt->bind_param("i", $userId);

if ($stmt->execute()) {
    $stmt->close();
    $conn->close();
    sendJSONResponse(true, 'User deleted successfully', null, 200);
} else {
    error_log("Database delete error: " . $stmt->error);
    $stmt->close();
    $conn->close();
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}
?>

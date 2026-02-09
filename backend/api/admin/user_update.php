<?php
// Set error reporting for debugging (remove in production)
error_reporting(E_ALL);
ini_set('display_errors', 0);
ini_set('log_errors', 1);

// Ensure no output before headers
ob_start();

require_once '../../config.php';

// Clear any output buffer
ob_clean();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

// Get JSON input
$rawInput = file_get_contents('php://input');
$input = json_decode($rawInput, true);

if (json_last_error() !== JSON_ERROR_NONE) {
    sendJSONResponse(false, 'Invalid JSON input: ' . json_last_error_msg(), null, 400);
}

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

// Build update query dynamically based on provided fields
$updateFields = [];
$updateValues = [];
$updateTypes = "";

if (isset($input['name']) && !empty(trim($input['name']))) {
    $updateFields[] = "name = ?";
    $updateValues[] = trim($input['name']);
    $updateTypes .= "s";
}

if (isset($input['email']) && !empty(trim($input['email']))) {
    // Validate email format
    if (!filter_var(trim($input['email']), FILTER_VALIDATE_EMAIL)) {
        $conn->close();
        sendJSONResponse(false, 'Invalid email format', null, 400);
    }
    
    // Check if email already exists for another user
    $checkStmt = $conn->prepare("SELECT id FROM users WHERE email = ? AND id != ?");
    $checkEmail = trim($input['email']);
    $checkStmt->bind_param("si", $checkEmail, $userId);
    $checkStmt->execute();
    $checkResult = $checkStmt->get_result();
    
    if ($checkResult->num_rows > 0) {
        $checkStmt->close();
        $conn->close();
        sendJSONResponse(false, 'Email already registered to another user', null, 409);
    }
    $checkStmt->close();
    
    $updateFields[] = "email = ?";
    $updateValues[] = $checkEmail;
    $updateTypes .= "s";
}

if (isset($input['phone'])) {
    $updateFields[] = "phone = ?";
    $updateValues[] = trim($input['phone']) ?: null;
    $updateTypes .= "s";
}

if (isset($input['username'])) {
    $username = trim($input['username']) ?: null;
    
    // If username is provided, check if it's taken by another user
    if (!empty($username)) {
        $checkStmt = $conn->prepare("SELECT id FROM users WHERE username = ? AND id != ?");
        $checkStmt->bind_param("si", $username, $userId);
        $checkStmt->execute();
        $checkResult = $checkStmt->get_result();
        
        if ($checkResult->num_rows > 0) {
            $checkStmt->close();
            $conn->close();
            sendJSONResponse(false, 'Username already taken by another user', null, 409);
        }
        $checkStmt->close();
    }
    
    $updateFields[] = "username = ?";
    $updateValues[] = $username;
    $updateTypes .= "s";
}

if (isset($input['address'])) {
    $updateFields[] = "address = ?";
    $updateValues[] = trim($input['address']) ?: null;
    $updateTypes .= "s";
}

if (isset($input['password']) && !empty(trim($input['password']))) {
    // Validate password length
    if (strlen(trim($input['password'])) < 6) {
        $conn->close();
        sendJSONResponse(false, 'Password must be at least 6 characters long', null, 400);
    }
    
    $passwordHash = password_hash(trim($input['password']), PASSWORD_DEFAULT);
    if ($passwordHash === false) {
        $conn->close();
        sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
    }
    
    $updateFields[] = "password_hash = ?";
    $updateValues[] = $passwordHash;
    $updateTypes .= "s";
}

if (isset($input['is_active'])) {
    $updateFields[] = "is_active = ?";
    $updateValues[] = (int)$input['is_active'];
    $updateTypes .= "i";
}

if (empty($updateFields)) {
    $conn->close();
    sendJSONResponse(false, 'No fields to update', null, 400);
}

// Add user_id and update types
$updateValues[] = $userId;
$updateTypes .= "i";

// Build and execute update query
$query = "UPDATE users SET " . implode(", ", $updateFields) . ", updated_at = CURRENT_TIMESTAMP WHERE id = ?";
$stmt = $conn->prepare($query);

if (!$stmt) {
    error_log("Database prepare error: " . $conn->error);
    $conn->close();
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}

$stmt->bind_param($updateTypes, ...$updateValues);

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
        sendJSONResponse(true, 'User updated successfully', $userData, 200);
    } else {
        $stmt->close();
        $conn->close();
        sendJSONResponse(false, 'User not found after update', null, 404);
    }
} else {
    error_log("Database update error: " . $stmt->error);
    $stmt->close();
    $conn->close();
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}
?>

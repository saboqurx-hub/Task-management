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
if (empty($input['name']) || empty($input['email']) || empty($input['password'])) {
    sendJSONResponse(false, 'Missing required fields: name, email, password', null, 400);
}

// Sanitize and validate inputs
$name = trim($input['name']);
$email = trim($input['email']);
$password = $input['password'];
$phone = isset($input['phone']) ? trim($input['phone']) : null;
$username = isset($input['username']) ? trim($input['username']) : null;
$address = isset($input['address']) ? trim($input['address']) : null;
$isActive = isset($input['is_active']) ? (int)$input['is_active'] : 1;

// Validate email format
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    sendJSONResponse(false, 'Invalid email format', null, 400);
}

// Validate password length (minimum 6 characters)
if (strlen($password) < 6) {
    sendJSONResponse(false, 'Password must be at least 6 characters long', null, 400);
}

// Get database connection
$conn = getDBConnection();

// Check if email already exists
$stmt = $conn->prepare("SELECT id FROM users WHERE email = ?");
if (!$stmt) {
    error_log("Database prepare error: " . $conn->error);
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}

$stmt->bind_param("s", $email);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows > 0) {
    $stmt->close();
    $conn->close();
    sendJSONResponse(false, 'Email already registered. Please use a different email.', null, 409);
}
$stmt->close();

// Check if username is provided and already exists
if (!empty($username)) {
    $stmt = $conn->prepare("SELECT id FROM users WHERE username = ?");
    if (!$stmt) {
        error_log("Database prepare error: " . $conn->error);
        sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
    }
    
    $stmt->bind_param("s", $username);
    $stmt->execute();
    $result = $stmt->get_result();
    
    if ($result->num_rows > 0) {
        $stmt->close();
        $conn->close();
        sendJSONResponse(false, 'Username already taken. Please choose a different username.', null, 409);
    }
    $stmt->close();
}

// Hash password securely
$passwordHash = password_hash($password, PASSWORD_DEFAULT);

if ($passwordHash === false) {
    error_log("Password hashing failed");
    $conn->close();
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}

// Insert new user
if (!empty($username)) {
    $stmt = $conn->prepare("INSERT INTO users (name, email, phone, username, password_hash, address, is_active) VALUES (?, ?, ?, ?, ?, ?, ?)");
    if (!$stmt) {
        error_log("Database prepare error: " . $conn->error);
        $conn->close();
        sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
    }
    $stmt->bind_param("ssssssi", $name, $email, $phone, $username, $passwordHash, $address, $isActive);
} else {
    $stmt = $conn->prepare("INSERT INTO users (name, email, phone, password_hash, address, is_active) VALUES (?, ?, ?, ?, ?, ?)");
    if (!$stmt) {
        error_log("Database prepare error: " . $conn->error);
        $conn->close();
        sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
    }
    $stmt->bind_param("sssssi", $name, $email, $phone, $passwordHash, $address, $isActive);
}

if ($stmt->execute()) {
    $userId = $conn->insert_id;
    
    // Fetch the created user (without password)
    $stmt = $conn->prepare("SELECT id, name, email, phone, username, address, is_active, created_at FROM users WHERE id = ?");
    $stmt->bind_param("i", $userId);
    $stmt->execute();
    $result = $stmt->get_result();
    $user = $result->fetch_assoc();
    
    // Format response data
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
    
    sendJSONResponse(true, 'User created successfully', $userData, 201);
} else {
    error_log("Database insert error: " . $stmt->error);
    $stmt->close();
    $conn->close();
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}
?>

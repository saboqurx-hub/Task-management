<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

// Get JSON input
$rawInput = file_get_contents('php://input');
$input = json_decode($rawInput, true);

// Debug logging (remove in production)
error_log("Admin login attempt - Raw input: " . $rawInput);
error_log("Admin login attempt - Parsed input: " . print_r($input, true));

// Validate required fields
if (empty($input['email']) || empty($input['password'])) {
    error_log("Admin login - Missing email or password");
    sendJSONResponse(false, 'Email and password are required', null, 400);
}

// Sanitize inputs
$email = trim($input['email']);
$password = $input['password'];

error_log("Admin login attempt for email: " . $email);

// Validate email format
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    error_log("Admin login - Invalid email format: " . $email);
    sendJSONResponse(false, 'Invalid email format', null, 400);
}

// Get database connection
$conn = getDBConnection();

if ($conn->connect_error) {
    error_log("Database connection error: " . $conn->connect_error);
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}

// Find admin by email
$stmt = $conn->prepare("SELECT id, name, email, password_hash FROM admins WHERE email = ?");
if (!$stmt) {
    error_log("Database prepare error: " . $conn->error);
    $conn->close();
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}

$stmt->bind_param("s", $email);
if (!$stmt->execute()) {
    error_log("Database execute error: " . $stmt->error);
    $stmt->close();
    $conn->close();
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}

$result = $stmt->get_result();

if ($result->num_rows === 0) {
    error_log("Admin login - No admin found with email: " . $email);
    $stmt->close();
    $conn->close();
    sendJSONResponse(false, 'Invalid email or password', null, 401);
}

$admin = $result->fetch_assoc();
$stmt->close();

// Verify password
if (empty($admin['password_hash'])) {
    error_log("Admin password hash is empty for email: " . $email);
    $conn->close();
    sendJSONResponse(false, 'Invalid email or password', null, 401);
}

if (!password_verify($password, $admin['password_hash'])) {
    error_log("Password verification failed for email: " . $email);
    $conn->close();
    sendJSONResponse(false, 'Invalid email or password', null, 401);
}

// Generate a simple token (using admin_id + timestamp for uniqueness)
$token = base64_encode($admin['id'] . ':' . time() . ':' . hash('sha256', $admin['email'] . $admin['password_hash']));

// Format response data (without password)
$adminData = [
    'admin_id' => (string)$admin['id'],
    'id' => (string)$admin['id'],
    'name' => $admin['name'],
    'email' => $admin['email'],
    'role' => 'admin',
    'token' => $token,
];

$conn->close();

sendJSONResponse(true, 'Login successful', $adminData, 200);
?>

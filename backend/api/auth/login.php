<?php
require_once '../../config.php';

// Ensure no output before JSON (prevent PHP warnings/notices from breaking JSON)
error_reporting(E_ALL);
ini_set('display_errors', 0);
ob_start();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

// Get JSON input
$rawInput = file_get_contents('php://input');
$input = json_decode($rawInput, true);

// Validate JSON parsing
if (json_last_error() !== JSON_ERROR_NONE) {
    sendJSONResponse(false, 'Invalid JSON format', null, 400);
}

// Validate required fields
if (empty($input['email']) || empty($input['password'])) {
    sendJSONResponse(false, 'Email and password are required', null, 400);
}

// Sanitize inputs
$email = trim(strtolower($input['email'])); // Normalize email to lowercase
$password = $input['password'];
$logFile = __DIR__ . '/../../../.cursor/debug.log';
$logDir = dirname($logFile);
if (!is_dir($logDir)) {
    @mkdir($logDir, 0755, true);
}

// #region agent log
$logData = ['sessionId' => 'login-debug', 'runId' => 'run1', 'hypothesisId' => 'E', 'location' => 'login.php:29', 'message' => 'Request parsed', 'data' => ['email_received' => $email, 'password_length' => strlen($password), 'raw_input_length' => strlen($rawInput)], 'timestamp' => time() * 1000];
@file_put_contents($logFile, json_encode($logData) . "\n", FILE_APPEND);
// #endregion

// Validate email format
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    sendJSONResponse(false, 'Invalid email format', null, 400);
}

// Get database connection
$conn = getDBConnection();

if ($conn->connect_error) {
    error_log("Database connection error: " . $conn->connect_error);
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}

// Try to find user in users table first
$stmt = $conn->prepare("SELECT id, name, email, phone, username, password_hash, address, is_active FROM users WHERE email = ?");
$userFound = false;
$role = null;
$userData = null;
$token = null;

if ($stmt) {
    $stmt->bind_param("s", $email);
    if ($stmt->execute()) {
        $result = $stmt->get_result();
        // #region agent log
        $logData = ['sessionId' => 'login-debug', 'runId' => 'run1', 'hypothesisId' => 'B', 'location' => 'login.php:54', 'message' => 'Users table query result', 'data' => ['email' => $email, 'num_rows' => $result->num_rows], 'timestamp' => time() * 1000];
        file_put_contents($logFile, json_encode($logData) . "\n", FILE_APPEND);
        // #endregion
        if ($result->num_rows > 0) {
            $user = $result->fetch_assoc();
            
            // Check if account is active
            if (isset($user['is_active']) && (int)$user['is_active'] !== 1) {
                $stmt->close();
                $conn->close();
                sendJSONResponse(false, 'Account is inactive', null, 403);
            }
            
            // #region agent log
            $verifyResult = password_verify($password, $user['password_hash']);
            $logData = ['sessionId' => 'login-debug', 'runId' => 'run1', 'hypothesisId' => 'C', 'location' => 'login.php:57', 'message' => 'Password verification (users)', 'data' => ['email' => $email, 'verify_result' => $verifyResult, 'hash_length' => strlen($user['password_hash']), 'hash_prefix' => substr($user['password_hash'], 0, 10)], 'timestamp' => time() * 1000];
            file_put_contents($logFile, json_encode($logData) . "\n", FILE_APPEND);
            // #endregion
            if ($verifyResult) {
                $userFound = true;
                $role = 'user';
                // Generate token for user
                $token = base64_encode($user['id'] . ':' . time() . ':' . hash('sha256', $user['email'] . $user['password_hash']));
                // Format response data (without password)
                $userData = [
                    'id' => (string)$user['id'],
                    'name' => $user['name'],
                    'email' => $user['email'],
                    'phoneNumber' => $user['phone'],
                    'username' => $user['username'],
                    'address' => $user['address'],
                    'role' => 'user',
                    'token' => $token,
                ];
            }
        }
    }
    $stmt->close();
}

// If user not found in users table, try admins table
if (!$userFound) {
    $stmt = $conn->prepare("SELECT id, name, email, password_hash FROM admins WHERE email = ?");
    if ($stmt) {
        $stmt->bind_param("s", $email);
        if ($stmt->execute()) {
            $result = $stmt->get_result();
            // #region agent log
            $logData = ['sessionId' => 'login-debug', 'runId' => 'run1', 'hypothesisId' => 'B', 'location' => 'login.php:85', 'message' => 'Admins table query result', 'data' => ['email' => $email, 'num_rows' => $result->num_rows], 'timestamp' => time() * 1000];
            file_put_contents($logFile, json_encode($logData) . "\n", FILE_APPEND);
            // #endregion
            if ($result->num_rows > 0) {
                $admin = $result->fetch_assoc();
                // #region agent log
                $hashEmpty = empty($admin['password_hash']);
                $verifyResult = !$hashEmpty ? password_verify($password, $admin['password_hash']) : false;
                $logData = ['sessionId' => 'login-debug', 'runId' => 'run1', 'hypothesisId' => 'C', 'location' => 'login.php:88', 'message' => 'Password verification (admins)', 'data' => ['email' => $email, 'hash_empty' => $hashEmpty, 'verify_result' => $verifyResult, 'hash_length' => $hashEmpty ? 0 : strlen($admin['password_hash']), 'hash_prefix' => $hashEmpty ? '' : substr($admin['password_hash'], 0, 10)], 'timestamp' => time() * 1000];
                file_put_contents($logFile, json_encode($logData) . "\n", FILE_APPEND);
                // #endregion
                if (!$hashEmpty && $verifyResult) {
                    $userFound = true;
                    $role = 'admin';
                    // Generate token for admin
                    $token = base64_encode($admin['id'] . ':' . time() . ':' . hash('sha256', $admin['email'] . $admin['password_hash']));
                    // Format response data (without password)
                    $userData = [
                        'id' => (string)$admin['id'],
                        'admin_id' => (string)$admin['id'],
                        'name' => $admin['name'],
                        'email' => $admin['email'],
                        'role' => 'admin',
                        'token' => $token,
                    ];
                }
            }
        }
        $stmt->close();
    } else {
        error_log("Database prepare error (admins): " . $conn->error);
    }
}

$conn->close();

// If user/admin not found or password incorrect
// #region agent log
$logData = ['sessionId' => 'login-debug', 'runId' => 'run1', 'hypothesisId' => 'A', 'location' => 'login.php:114', 'message' => 'Final login result', 'data' => ['email' => $email, 'user_found' => $userFound, 'role' => $role], 'timestamp' => time() * 1000];
file_put_contents($logFile, json_encode($logData) . "\n", FILE_APPEND);
// #endregion
if (!$userFound) {
    sendJSONResponse(false, 'Invalid email or password', null, 401);
}

// Return success response with standardized structure: {success, message, data: {token, user: {...}}}
// Ensure userData is valid
if ($userData === null || !is_array($userData)) {
    error_log("Login error: userData is null or invalid");
    sendJSONResponse(false, 'Server error: Invalid user data', null, 500);
}

// Extract token from userData if it exists
$token = isset($userData['token']) ? $userData['token'] : bin2hex(random_bytes(24));

// Create a clean user object without token
$cleanUserData = $userData;
unset($cleanUserData['token']);

// Ensure role is set
if (!isset($cleanUserData['role'])) {
    $cleanUserData['role'] = $role ?? 'user';
}

// Structure response as: data: {token, user: {...}}
$responseData = [
    'token' => $token,
    'user' => $cleanUserData
];

// Log response structure for debugging
error_log("Login response structure: " . json_encode(['token' => '***', 'user_keys' => array_keys($cleanUserData)]));

sendJSONResponse(true, 'Login successful', $responseData, 200);
?>

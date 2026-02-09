<?php
// Script to create admin user in the users table
// This is needed because login.php checks the users table (not admins table)
// Run once via: http://localhost/task_api/api/auth/create_admin_user.php

require_once '../../config.php';

// Get database connection
$conn = getDBConnection();

if ($conn->connect_error) {
    die(json_encode([
        'success' => false,
        'message' => 'Database connection failed: ' . $conn->connect_error
    ], JSON_PRETTY_PRINT));
}

// Admin user details
$name = 'Admin';
$email = 'admin@taskmgs.com';
$username = 'admin';
$password = 'admin123';

// Generate password hash
$passwordHash = password_hash($password, PASSWORD_DEFAULT);

// Check if admin user already exists
$stmt = $conn->prepare("SELECT id FROM users WHERE email = ?");
$stmt->bind_param("s", $email);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows > 0) {
    // Update existing admin user password
    $stmt = $conn->prepare("UPDATE users SET password_hash = ?, username = ?, is_active = 1 WHERE email = ?");
    $stmt->bind_param("sss", $passwordHash, $username, $email);
    
    if ($stmt->execute()) {
        echo json_encode([
            'success' => true,
            'message' => 'Admin user password updated successfully',
            'email' => $email,
            'username' => $username,
            'password' => $password,
            'note' => 'Login endpoint checks users table and assigns role based on email/username'
        ], JSON_PRETTY_PRINT);
    } else {
        echo json_encode([
            'success' => false,
            'message' => 'Failed to update admin user: ' . $stmt->error
        ], JSON_PRETTY_PRINT);
    }
} else {
    // Insert new admin user
    $stmt = $conn->prepare("INSERT INTO users (name, email, username, password_hash, is_active) VALUES (?, ?, ?, ?, 1)");
    $stmt->bind_param("ssss", $name, $email, $username, $passwordHash);
    
    if ($stmt->execute()) {
        echo json_encode([
            'success' => true,
            'message' => 'Admin user created successfully in users table',
            'email' => $email,
            'username' => $username,
            'password' => $password,
            'role' => 'admin',
            'note' => 'Login endpoint checks users table and assigns role based on email/username'
        ], JSON_PRETTY_PRINT);
    } else {
        echo json_encode([
            'success' => false,
            'message' => 'Failed to create admin user: ' . $stmt->error
        ], JSON_PRETTY_PRINT);
    }
}

$stmt->close();
$conn->close();
?>

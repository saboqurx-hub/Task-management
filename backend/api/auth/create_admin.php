<?php
// Script to create admin account with correct password hash
// Run once via: http://localhost/task_api/api/auth/create_admin.php

require_once '../../config.php';

// Get database connection
$conn = getDBConnection();

// Admin details
$name = 'Admin';
$email = 'admin@taskmgs.com';
$password = 'admin123';

// Generate password hash
$passwordHash = password_hash($password, PASSWORD_DEFAULT);

// Check if admin already exists
$stmt = $conn->prepare("SELECT id FROM admins WHERE email = ?");
$stmt->bind_param("s", $email);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows > 0) {
    // Update existing admin password
    $stmt = $conn->prepare("UPDATE admins SET password_hash = ? WHERE email = ?");
    $stmt->bind_param("ss", $passwordHash, $email);
    
    if ($stmt->execute()) {
        echo json_encode([
            'success' => true,
            'message' => 'Admin password updated successfully',
            'email' => $email,
            'password' => $password,
            'hash' => $passwordHash
        ], JSON_PRETTY_PRINT);
    } else {
        echo json_encode([
            'success' => false,
            'message' => 'Failed to update admin: ' . $stmt->error
        ], JSON_PRETTY_PRINT);
    }
} else {
    // Insert new admin
    $stmt = $conn->prepare("INSERT INTO admins (name, email, password_hash) VALUES (?, ?, ?)");
    $stmt->bind_param("sss", $name, $email, $passwordHash);
    
    if ($stmt->execute()) {
        echo json_encode([
            'success' => true,
            'message' => 'Admin account created successfully',
            'email' => $email,
            'password' => $password,
            'hash' => $passwordHash
        ], JSON_PRETTY_PRINT);
    } else {
        echo json_encode([
            'success' => false,
            'message' => 'Failed to create admin: ' . $stmt->error
        ], JSON_PRETTY_PRINT);
    }
}

$stmt->close();
$conn->close();
?>

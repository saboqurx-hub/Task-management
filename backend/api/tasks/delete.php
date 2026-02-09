<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST' && $_SERVER['REQUEST_METHOD'] !== 'DELETE') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

// Get JSON input or query parameter
$input = json_decode(file_get_contents('php://input'), true);
$taskId = isset($input['id']) ? intval($input['id']) : (isset($_GET['id']) ? intval($_GET['id']) : null);

if (!$taskId) {
    sendJSONResponse(false, 'Task ID is required', null, 400);
}

$conn = getDBConnection();

// Check if task exists
$checkStmt = $conn->prepare("SELECT id FROM tasks WHERE id = ?");
$checkStmt->bind_param("i", $taskId);
$checkStmt->execute();
$checkResult = $checkStmt->get_result();

if ($checkResult->num_rows === 0) {
    $checkStmt->close();
    $conn->close();
    sendJSONResponse(false, 'Task not found', null, 404);
}
$checkStmt->close();

// Delete task
$stmt = $conn->prepare("DELETE FROM tasks WHERE id = ?");
$stmt->bind_param("i", $taskId);

if ($stmt->execute()) {
    sendJSONResponse(true, 'Task deleted successfully', null);
} else {
    sendJSONResponse(false, 'Failed to delete task: ' . $stmt->error, null, 500);
}

$stmt->close();
$conn->close();
?>

<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST' && $_SERVER['REQUEST_METHOD'] !== 'PUT') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

// Get JSON input
$input = json_decode(file_get_contents('php://input'), true);

if (!isset($input['id']) || empty($input['id'])) {
    sendJSONResponse(false, 'Task ID is required', null, 400);
}

$taskId = intval($input['id']);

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

// Build update query dynamically based on provided fields
$updateFields = [];
$params = [];
$types = "";

if (isset($input['title'])) {
    $updateFields[] = "title = ?";
    $params[] = trim($input['title']);
    $types .= "s";
}

if (isset($input['task_date'])) {
    if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $input['task_date'])) {
        sendJSONResponse(false, 'Invalid date format. Use YYYY-MM-DD', null, 400);
    }
    $updateFields[] = "task_date = ?";
    $params[] = trim($input['task_date']);
    $types .= "s";
}

if (isset($input['start_time'])) {
    if (!preg_match('/^\d{2}:\d{2}$/', $input['start_time'])) {
        sendJSONResponse(false, 'Invalid time format. Use HH:MM', null, 400);
    }
    $updateFields[] = "start_time = ?";
    $params[] = trim($input['start_time']);
    $types .= "s";
}

if (isset($input['end_time'])) {
    if (!preg_match('/^\d{2}:\d{2}$/', $input['end_time'])) {
        sendJSONResponse(false, 'Invalid time format. Use HH:MM', null, 400);
    }
    $updateFields[] = "end_time = ?";
    $params[] = trim($input['end_time']);
    $types .= "s";
}

if (isset($input['description'])) {
    $updateFields[] = "description = ?";
    $params[] = trim($input['description']);
    $types .= "s";
}

if (isset($input['category'])) {
    $updateFields[] = "category = ?";
    $params[] = trim($input['category']);
    $types .= "s";
}

if (isset($input['is_completed'])) {
    $updateFields[] = "is_completed = ?";
    $params[] = $input['is_completed'] ? 1 : 0;
    $types .= "i";
}

if (isset($input['activity_type'])) {
    $updateFields[] = "activity_type = ?";
    $params[] = trim($input['activity_type']);
    $types .= "s";
}

if (empty($updateFields)) {
    sendJSONResponse(false, 'No fields to update', null, 400);
}

$params[] = $taskId;
$types .= "i";

$query = "UPDATE tasks SET " . implode(", ", $updateFields) . " WHERE id = ?";
$stmt = $conn->prepare($query);

if (!$stmt) {
    sendJSONResponse(false, 'Database error: ' . $conn->error, null, 500);
}

$stmt->bind_param($types, ...$params);

if ($stmt->execute()) {
    // Fetch updated task
    $result = $conn->query("SELECT * FROM tasks WHERE id = $taskId");
    $task = $result->fetch_assoc();
    
    $taskData = [
        'id' => (string)$task['id'],
        'title' => $task['title'],
        'description' => $task['description'],
        'date' => $task['task_date'] . 'T00:00:00',
        'startTime' => $task['start_time'],
        'endTime' => $task['end_time'],
        'category' => $task['category'],
        'isCompleted' => (bool)$task['is_completed'],
        'userId' => $task['user_id'],
        'activityType' => $task['activity_type']
    ];
    
    sendJSONResponse(true, 'Task updated successfully', $taskData);
} else {
    sendJSONResponse(false, 'Failed to update task: ' . $stmt->error, null, 500);
}

$stmt->close();
$conn->close();
?>

<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

// Get JSON input
$input = json_decode(file_get_contents('php://input'), true);

// Validate required fields
if (empty($input['title']) || empty($input['task_date']) || empty($input['start_time']) || empty($input['end_time'])) {
    sendJSONResponse(false, 'Missing required fields: title, task_date, start_time, end_time', null, 400);
}

// Sanitize inputs
$title = trim($input['title']);
$taskDate = trim($input['task_date']);
$startTime = trim($input['start_time']);
$endTime = trim($input['end_time']);
$description = isset($input['description']) ? trim($input['description']) : '';
$category = isset($input['category']) ? trim($input['category']) : '';
$userId = isset($input['user_id']) ? trim($input['user_id']) : 'user_1';
$activityType = isset($input['activity_type']) ? trim($input['activity_type']) : null;

// Validate date format
if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $taskDate)) {
    sendJSONResponse(false, 'Invalid date format. Use YYYY-MM-DD', null, 400);
}

// Validate time format
if (!preg_match('/^\d{2}:\d{2}$/', $startTime) || !preg_match('/^\d{2}:\d{2}$/', $endTime)) {
    sendJSONResponse(false, 'Invalid time format. Use HH:MM', null, 400);
}

$conn = getDBConnection();

// Prepare statement
$stmt = $conn->prepare("INSERT INTO tasks (title, task_date, start_time, end_time, description, category, user_id, activity_type) VALUES (?, ?, ?, ?, ?, ?, ?, ?)");

if (!$stmt) {
    sendJSONResponse(false, 'Database error: ' . $conn->error, null, 500);
}

$stmt->bind_param("ssssssss", $title, $taskDate, $startTime, $endTime, $description, $category, $userId, $activityType);

if ($stmt->execute()) {
    $taskId = $conn->insert_id;
    
    // Fetch the created task
    $result = $conn->query("SELECT * FROM tasks WHERE id = $taskId");
    $task = $result->fetch_assoc();
    
    // Format response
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
    
    sendJSONResponse(true, 'Task created successfully', $taskData, 201);
} else {
    sendJSONResponse(false, 'Failed to create task: ' . $stmt->error, null, 500);
}

$stmt->close();
$conn->close();
?>

<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

// Get JSON input
$input = json_decode(file_get_contents('php://input'), true);

// Validate required fields
if (empty($input['task_id']) || empty($input['user_id'])) {
    sendJSONResponse(false, 'Task ID and User ID are required', null, 400);
}

$taskId = (int)$input['task_id'];
$userId = (int)$input['user_id'];

// Get database connection
$conn = getDBConnection();

// Check if user exists and is active
$stmt = $conn->prepare("SELECT id FROM users WHERE id = ? AND is_active = 1");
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
    sendJSONResponse(false, 'User not found or inactive', null, 404);
}

$stmt->close();

// Update task assignment
$stmt = $conn->prepare("UPDATE tasks SET user_id = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?");
if (!$stmt) {
    error_log("Database prepare error: " . $conn->error);
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}

$stmt->bind_param("ii", $userId, $taskId);

if ($stmt->execute()) {
    // Fetch updated task with user info
    $result = $conn->query("SELECT t.*, u.name as user_name, u.email as user_email 
                           FROM tasks t 
                           LEFT JOIN users u ON t.user_id = u.id 
                           WHERE t.id = $taskId");
    $task = $result->fetch_assoc();
    
    if ($task) {
        $taskData = [
            'id' => (string)$task['id'],
            'title' => $task['title'],
            'description' => $task['description'],
            'date' => $task['task_date'] . 'T00:00:00',
            'startTime' => $task['start_time'],
            'endTime' => $task['end_time'],
            'category' => $task['category'],
            'isCompleted' => (bool)$task['is_completed'],
            'userId' => (string)$task['user_id'],
            'userName' => $task['user_name'],
            'userEmail' => $task['user_email'],
            'activityType' => $task['activity_type']
        ];
        
        $stmt->close();
        $conn->close();
        sendJSONResponse(true, 'Task assigned successfully', $taskData, 200);
    } else {
        $stmt->close();
        $conn->close();
        sendJSONResponse(false, 'Task not found', null, 404);
    }
} else {
    error_log("Database update error: " . $stmt->error);
    $stmt->close();
    $conn->close();
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}
?>

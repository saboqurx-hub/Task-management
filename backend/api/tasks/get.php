<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

if (!isset($_GET['id']) || empty($_GET['id'])) {
    sendJSONResponse(false, 'Task ID is required', null, 400);
}

$taskId = intval($_GET['id']);

$conn = getDBConnection();

$stmt = $conn->prepare("SELECT * FROM tasks WHERE id = ?");
$stmt->bind_param("i", $taskId);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 0) {
    $stmt->close();
    $conn->close();
    sendJSONResponse(false, 'Task not found', null, 404);
}

$row = $result->fetch_assoc();

$taskData = [
    'id' => (string)$row['id'],
    'title' => $row['title'],
    'description' => $row['description'],
    'date' => $row['task_date'] . 'T00:00:00',
    'startTime' => $row['start_time'],
    'endTime' => $row['end_time'],
    'category' => $row['category'],
    'isCompleted' => (bool)$row['is_completed'],
    'userId' => $row['user_id'],
    'activityType' => $row['activity_type']
];

$stmt->close();
$conn->close();

sendJSONResponse(true, 'Task retrieved successfully', $taskData);
?>

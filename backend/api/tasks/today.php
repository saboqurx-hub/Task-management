<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

$conn = getDBConnection();

// Get query parameters
$userId = isset($_GET['user_id']) ? $_GET['user_id'] : null;

// Get today's date in YYYY-MM-DD format
$today = date('Y-m-d');

// Build query
$query = "SELECT * FROM tasks WHERE task_date = ?";
$params = [$today];
$types = "s";

if ($userId) {
    $query .= " AND user_id = ?";
    $params[] = $userId;
    $types .= "s";
}

$query .= " ORDER BY start_time ASC";

$stmt = $conn->prepare($query);

if (!$stmt) {
    sendJSONResponse(false, 'Database error: ' . $conn->error, null, 500);
}

$stmt->bind_param($types, ...$params);
$stmt->execute();
$result = $stmt->get_result();

$tasks = [];
while ($row = $result->fetch_assoc()) {
    $tasks[] = [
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
}

$stmt->close();
$conn->close();

sendJSONResponse(true, 'Today\'s tasks retrieved successfully', $tasks);
?>

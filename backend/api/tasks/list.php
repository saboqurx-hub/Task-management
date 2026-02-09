<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

$conn = getDBConnection();

// Get query parameters
$date = isset($_GET['date']) ? $_GET['date'] : null;
$userId = isset($_GET['user_id']) ? $_GET['user_id'] : null;

// Build query
$query = "SELECT * FROM tasks WHERE 1=1";
$params = [];
$types = "";

if ($date) {
    // Validate date format
    if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $date)) {
        sendJSONResponse(false, 'Invalid date format. Use YYYY-MM-DD', null, 400);
    }
    $query .= " AND task_date = ?";
    $params[] = $date;
    $types .= "s";
}

if ($userId) {
    $query .= " AND user_id = ?";
    $params[] = $userId;
    $types .= "s";
}

$query .= " ORDER BY task_date ASC, start_time ASC";

$stmt = $conn->prepare($query);

if (!$stmt) {
    sendJSONResponse(false, 'Database error: ' . $conn->error, null, 500);
}

if (!empty($params)) {
    $stmt->bind_param($types, ...$params);
}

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

sendJSONResponse(true, 'Tasks retrieved successfully', $tasks);
?>

<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

$conn = getDBConnection();

// Get query parameters
$userId = isset($_GET['user_id']) ? intval($_GET['user_id']) : null;

if (!$userId) {
    sendJSONResponse(false, 'User ID is required', null, 400);
}

// Get upcoming tasks (not completed, date >= today)
// For now, we'll use tasks table. In a full implementation, you'd have a reminders table with remind_at
$today = date('Y-m-d');
$now = date('H:i:s');

$query = "SELECT * FROM tasks 
          WHERE user_id = ? 
          AND (is_completed = 0 OR is_completed IS NULL)
          AND (task_date > ? OR (task_date = ? AND start_time >= ?))
          ORDER BY task_date ASC, start_time ASC
          LIMIT 50";

$stmt = $conn->prepare($query);

if (!$stmt) {
    sendJSONResponse(false, 'Database error: ' . $conn->error, null, 500);
}

$stmt->bind_param("isss", $userId, $today, $today, $now);
$stmt->execute();
$result = $stmt->get_result();

$reminders = [];
while ($row = $result->fetch_assoc()) {
    $reminders[] = [
        'id' => (string)$row['id'],
        'task_id' => (string)$row['id'],
        'title' => $row['title'],
        'description' => $row['description'],
        'date' => $row['task_date'] . 'T00:00:00',
        'startTime' => $row['start_time'],
        'endTime' => $row['end_time'],
        'category' => $row['category'],
        'remindAt' => $row['task_date'] . 'T' . $row['start_time'] . ':00', // Use start_time as reminder time
        'userId' => $row['user_id'],
    ];
}

$stmt->close();
$conn->close();

sendJSONResponse(true, 'Upcoming reminders retrieved successfully', $reminders);
?>

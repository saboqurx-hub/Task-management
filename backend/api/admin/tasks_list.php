<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

$conn = getDBConnection();

try {
    // Get query parameters
    $userId = isset($_GET['user_id']) ? (int)$_GET['user_id'] : null;
    $isCompleted = isset($_GET['is_completed']) ? (int)$_GET['is_completed'] : null;
    
    $query = "SELECT t.*, u.name as user_name, u.email as user_email 
              FROM tasks t 
              LEFT JOIN users u ON t.user_id = u.id";
    $conditions = [];
    
    if ($userId !== null) {
        $conditions[] = "t.user_id = $userId";
    }
    
    if ($isCompleted !== null) {
        $conditions[] = "t.is_completed = $isCompleted";
    }
    
    if (!empty($conditions)) {
        $query .= " WHERE " . implode(" AND ", $conditions);
    }
    
    $query .= " ORDER BY t.created_at DESC";
    
    $result = $conn->query($query);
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
            'userId' => (string)$row['user_id'],
            'userName' => $row['user_name'],
            'userEmail' => $row['user_email'],
            'activityType' => $row['activity_type'],
            'createdAt' => $row['created_at']
        ];
    }
    
    $conn->close();
    sendJSONResponse(true, 'Tasks retrieved successfully', $tasks, 200);
    
} catch (Exception $e) {
    error_log("Error fetching tasks: " . $e->getMessage());
    $conn->close();
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}
?>

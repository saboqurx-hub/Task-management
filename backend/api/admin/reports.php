<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

$conn = getDBConnection();

try {
    // Get query parameters for filtering
    $startDate = isset($_GET['start_date']) ? $_GET['start_date'] : null;
    $endDate = isset($_GET['end_date']) ? $_GET['end_date'] : null;
    $category = isset($_GET['category']) ? $_GET['category'] : null;
    $isCompleted = isset($_GET['is_completed']) ? $_GET['is_completed'] : null;
    $userId = isset($_GET['user_id']) ? (int)$_GET['user_id'] : null;
    
    // Build query with filters
    $query = "SELECT t.*, u.name as user_name, u.email as user_email 
              FROM tasks t 
              LEFT JOIN users u ON t.user_id = u.id 
              WHERE 1=1";
    $params = [];
    $types = "";
    
    if ($startDate) {
        // Validate date format
        if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $startDate)) {
            sendJSONResponse(false, 'Invalid start_date format. Use YYYY-MM-DD', null, 400);
        }
        $query .= " AND t.task_date >= ?";
        $params[] = $startDate;
        $types .= "s";
    }
    
    if ($endDate) {
        // Validate date format
        if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $endDate)) {
            sendJSONResponse(false, 'Invalid end_date format. Use YYYY-MM-DD', null, 400);
        }
        $query .= " AND t.task_date <= ?";
        $params[] = $endDate;
        $types .= "s";
    }
    
    if ($category) {
        $query .= " AND t.category = ?";
        $params[] = $category;
        $types .= "s";
    }
    
    if ($isCompleted !== null) {
        $query .= " AND t.is_completed = ?";
        $params[] = (int)$isCompleted;
        $types .= "i";
    }
    
    if ($userId !== null) {
        $query .= " AND t.user_id = ?";
        $params[] = $userId;
        $types .= "i";
    }
    
    $query .= " ORDER BY t.task_date DESC, t.created_at DESC";
    
    // Prepare and execute query
    if (!empty($params)) {
        $stmt = $conn->prepare($query);
        if (!$stmt) {
            error_log("Database prepare error: " . $conn->error);
            sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
        }
        $stmt->bind_param($types, ...$params);
        $stmt->execute();
        $result = $stmt->get_result();
    } else {
        $result = $conn->query($query);
    }
    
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
    
    // Calculate statistics
    $totalTasks = count($tasks);
    $completedTasks = count(array_filter($tasks, fn($t) => $t['isCompleted'] === true));
    $pendingTasks = $totalTasks - $completedTasks;
    $completionRate = $totalTasks > 0 ? round(($completedTasks / $totalTasks) * 100, 2) : 0;
    
    // Get category distribution
    $categoryDistribution = [];
    foreach ($tasks as $task) {
        $cat = $task['category'] ?: 'Uncategorized';
        $categoryDistribution[$cat] = ($categoryDistribution[$cat] ?? 0) + 1;
    }
    
    $categoryStats = [];
    foreach ($categoryDistribution as $cat => $count) {
        $categoryStats[] = [
            'category' => $cat,
            'count' => $count
        ];
    }
    
    $reportData = [
        'tasks' => $tasks,
        'statistics' => [
            'totalTasks' => $totalTasks,
            'completedTasks' => $completedTasks,
            'pendingTasks' => $pendingTasks,
            'completionRate' => $completionRate,
            'categoryDistribution' => $categoryStats,
        ],
        'filters' => [
            'startDate' => $startDate,
            'endDate' => $endDate,
            'category' => $category,
            'isCompleted' => $isCompleted !== null ? (bool)$isCompleted : null,
            'userId' => $userId,
        ]
    ];
    
    if (!empty($params)) {
        $stmt->close();
    }
    $conn->close();
    sendJSONResponse(true, 'Report generated successfully', $reportData, 200);
    
} catch (Exception $e) {
    error_log("Error generating report: " . $e->getMessage());
    $conn->close();
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}
?>

<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    sendJSONResponse(false, 'Method not allowed', null, 405);
}

$conn = getDBConnection();

try {
    // Get total users
    $result = $conn->query("SELECT COUNT(*) as total FROM users WHERE is_active = 1");
    $totalUsers = $result->fetch_assoc()['total'];
    
    // Get total tasks
    $result = $conn->query("SELECT COUNT(*) as total FROM tasks");
    $totalTasks = $result->fetch_assoc()['total'];
    
    // Get completed tasks
    $result = $conn->query("SELECT COUNT(*) as total FROM tasks WHERE is_completed = 1");
    $completedTasks = $result->fetch_assoc()['total'];
    
    // Get pending tasks
    $pendingTasks = $totalTasks - $completedTasks;
    
    // Get tasks by category
    $result = $conn->query("SELECT category, COUNT(*) as count FROM tasks GROUP BY category");
    $tasksByCategory = [];
    while ($row = $result->fetch_assoc()) {
        $tasksByCategory[] = [
            'category' => $row['category'] ?: 'Uncategorized',
            'count' => (int)$row['count']
        ];
    }
    
    // Get recent users (last 5)
    $result = $conn->query("SELECT id, name, email, phone, created_at FROM users ORDER BY created_at DESC LIMIT 5");
    $recentUsers = [];
    while ($row = $result->fetch_assoc()) {
        $recentUsers[] = [
            'id' => (string)$row['id'],
            'name' => $row['name'],
            'email' => $row['email'],
            'phone' => $row['phone'],
            'created_at' => $row['created_at']
        ];
    }
    
    $stats = [
        'totalUsers' => (int)$totalUsers,
        'totalTasks' => (int)$totalTasks,
        'completedTasks' => (int)$completedTasks,
        'pendingTasks' => (int)$pendingTasks,
        'tasksByCategory' => $tasksByCategory,
        'recentUsers' => $recentUsers
    ];
    
    $conn->close();
    sendJSONResponse(true, 'Stats retrieved successfully', $stats, 200);
    
} catch (Exception $e) {
    error_log("Error fetching stats: " . $e->getMessage());
    $conn->close();
    sendJSONResponse(false, 'Server error occurred. Please try again later.', null, 500);
}
?>

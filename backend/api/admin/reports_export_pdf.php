<?php
require_once '../../config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    http_response_code(405);
    header("Content-Type: application/json");
    echo json_encode(['success' => false, 'message' => 'Method not allowed']);
    exit;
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
        if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $startDate)) {
            http_response_code(400);
            header("Content-Type: application/json");
            echo json_encode(['success' => false, 'message' => 'Invalid start_date format. Use YYYY-MM-DD']);
            exit;
        }
        $query .= " AND t.task_date >= ?";
        $params[] = $startDate;
        $types .= "s";
    }
    
    if ($endDate) {
        if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $endDate)) {
            http_response_code(400);
            header("Content-Type: application/json");
            echo json_encode(['success' => false, 'message' => 'Invalid end_date format. Use YYYY-MM-DD']);
            exit;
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
    
    // Execute query
    if (!empty($params)) {
        $stmt = $conn->prepare($query);
        if (!$stmt) {
            error_log("Database prepare error: " . $conn->error);
            http_response_code(500);
            header("Content-Type: application/json");
            echo json_encode(['success' => false, 'message' => 'Server error occurred.']);
            exit;
        }
        $stmt->bind_param($types, ...$params);
        $stmt->execute();
        $result = $stmt->get_result();
    } else {
        $result = $conn->query($query);
    }
    
    // Get statistics
    $totalTasks = $result->num_rows;
    $completedTasks = 0;
    $tasks = [];
    
    while ($row = $result->fetch_assoc()) {
        if ($row['is_completed']) {
            $completedTasks++;
        }
        $tasks[] = $row;
    }
    
    $pendingTasks = $totalTasks - $completedTasks;
    $completionRate = $totalTasks > 0 ? ($completedTasks / $totalTasks * 100) : 0;
    
    // Get total users count
    $userResult = $conn->query("SELECT COUNT(*) as total FROM users WHERE is_active = 1");
    $totalUsers = $userResult->fetch_assoc()['total'];
    
    // Generate HTML for PDF (will be converted by client or server)
    $html = generatePDFHTML($tasks, $totalUsers, $totalTasks, $completedTasks, $pendingTasks, $completionRate);
    
    // Set headers for PDF download
    header('Content-Type: application/pdf');
    header('Content-Disposition: attachment; filename="tasks_report_' . date('Y-m-d') . '.pdf"');
    
    // For now, return JSON with HTML content (client will generate PDF)
    // Or use a library like TCPDF/FPDF if available
    header('Content-Type: application/json');
    echo json_encode([
        'success' => true,
        'html' => $html,
        'data' => [
            'tasks' => $tasks,
            'stats' => [
                'totalUsers' => (int)$totalUsers,
                'totalTasks' => $totalTasks,
                'completedTasks' => $completedTasks,
                'pendingTasks' => $pendingTasks,
                'completionRate' => round($completionRate, 2)
            ]
        ]
    ]);
    
    if (!empty($params) && isset($stmt)) {
        $stmt->close();
    }
    $conn->close();
    exit;
    
} catch (Exception $e) {
    error_log("Error exporting PDF report: " . $e->getMessage());
    http_response_code(500);
    header("Content-Type: application/json");
    echo json_encode(['success' => false, 'message' => 'Server error occurred. Please try again later.']);
    if (!empty($params) && isset($stmt)) {
        $stmt->close();
    }
    $conn->close();
    exit;
}

function generatePDFHTML($tasks, $totalUsers, $totalTasks, $completedTasks, $pendingTasks, $completionRate) {
    $html = '<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Tasks Report</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        h1 { color: #333; border-bottom: 2px solid #4CAF50; padding-bottom: 10px; }
        h2 { color: #666; margin-top: 30px; }
        table { width: 100%; border-collapse: collapse; margin-top: 20px; }
        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
        th { background-color: #4CAF50; color: white; }
        tr:nth-child(even) { background-color: #f2f2f2; }
        .stats { display: flex; justify-content: space-around; margin: 20px 0; }
        .stat-box { background-color: #f9f9f9; padding: 15px; border-radius: 5px; text-align: center; min-width: 150px; }
        .stat-value { font-size: 24px; font-weight: bold; color: #4CAF50; }
        .stat-label { color: #666; margin-top: 5px; }
        .completed { color: #4CAF50; }
        .pending { color: #FF9800; }
    </style>
</head>
<body>
    <h1>Tasks Management System - Report</h1>
    <p><strong>Generated on:</strong> ' . date('Y-m-d H:i:s') . '</p>
    
    <div class="stats">
        <div class="stat-box">
            <div class="stat-value">' . $totalUsers . '</div>
            <div class="stat-label">Total Users</div>
        </div>
        <div class="stat-box">
            <div class="stat-value">' . $totalTasks . '</div>
            <div class="stat-label">Total Tasks</div>
        </div>
        <div class="stat-box">
            <div class="stat-value completed">' . $completedTasks . '</div>
            <div class="stat-label">Completed</div>
        </div>
        <div class="stat-box">
            <div class="stat-value pending">' . $pendingTasks . '</div>
            <div class="stat-label">Pending</div>
        </div>
        <div class="stat-box">
            <div class="stat-value">' . number_format($completionRate, 1) . '%</div>
            <div class="stat-label">Completion Rate</div>
        </div>
    </div>
    
    <h2>Tasks Details</h2>
    <table>
        <thead>
            <tr>
                <th>ID</th>
                <th>Title</th>
                <th>Description</th>
                <th>Date</th>
                <th>Start Time</th>
                <th>End Time</th>
                <th>Category</th>
                <th>Status</th>
                <th>User</th>
            </tr>
        </thead>
        <tbody>';
    
    foreach ($tasks as $task) {
        $status = $task['is_completed'] ? '<span class="completed">Completed</span>' : '<span class="pending">Pending</span>';
        $html .= '<tr>
            <td>' . htmlspecialchars($task['id']) . '</td>
            <td>' . htmlspecialchars($task['title']) . '</td>
            <td>' . htmlspecialchars(substr($task['description'] ?? '', 0, 50)) . '</td>
            <td>' . htmlspecialchars($task['task_date']) . '</td>
            <td>' . htmlspecialchars($task['start_time']) . '</td>
            <td>' . htmlspecialchars($task['end_time']) . '</td>
            <td>' . htmlspecialchars($task['category'] ?: 'Uncategorized') . '</td>
            <td>' . $status . '</td>
            <td>' . htmlspecialchars($task['user_name'] ?? 'N/A') . '</td>
        </tr>';
    }
    
    $html .= '</tbody>
    </table>
</body>
</html>';
    
    return $html;
}
?>

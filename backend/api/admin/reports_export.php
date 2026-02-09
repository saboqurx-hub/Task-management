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
    // Get query parameters for filtering (same as reports.php)
    $startDate = isset($_GET['start_date']) ? $_GET['start_date'] : null;
    $endDate = isset($_GET['end_date']) ? $_GET['end_date'] : null;
    $category = isset($_GET['category']) ? $_GET['category'] : null;
    $isCompleted = isset($_GET['is_completed']) ? $_GET['is_completed'] : null;
    $userId = isset($_GET['user_id']) ? (int)$_GET['user_id'] : null;
    
    // Build query with filters (same logic as reports.php)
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
    
    // Set headers for CSV download
    header('Content-Type: text/csv; charset=utf-8');
    header('Content-Disposition: attachment; filename="tasks_report_' . date('Y-m-d') . '.csv"');
    
    // Open output stream
    $output = fopen('php://output', 'w');
    
    // Add UTF-8 BOM for Excel compatibility
    fprintf($output, chr(0xEF).chr(0xBB).chr(0xBF));
    
    // CSV Header
    fputcsv($output, [
        'ID', 'Title', 'Description', 'Date', 'Start Time', 'End Time',
        'Category', 'Status', 'User Name', 'User Email', 'Created At'
    ]);
    
    // CSV Data Rows
    while ($row = $result->fetch_assoc()) {
        fputcsv($output, [
            $row['id'],
            $row['title'],
            $row['description'] ?? '',
            $row['task_date'],
            $row['start_time'],
            $row['end_time'],
            $row['category'] ?: 'Uncategorized',
            $row['is_completed'] ? 'Completed' : 'Pending',
            $row['user_name'] ?? 'N/A',
            $row['user_email'] ?? 'N/A',
            $row['created_at']
        ]);
    }
    
    fclose($output);
    
    if (!empty($params)) {
        $stmt->close();
    }
    $conn->close();
    exit;
    
} catch (Exception $e) {
    error_log("Error exporting report: " . $e->getMessage());
    http_response_code(500);
    header("Content-Type: application/json");
    echo json_encode(['success' => false, 'message' => 'Server error occurred. Please try again later.']);
    if (!empty($params) && isset($stmt)) {
        $stmt->close();
    }
    $conn->close();
    exit;
}
?>

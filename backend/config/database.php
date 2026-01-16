<?php
// Database Configuration

define('DB_HOST', 'localhost');
define('DB_USER', 'root');
define('DB_PASS', '');
define('DB_NAME', 'cashnote');
define('DB_PORT', 3306);

// Create connection using mysqli
$conn = new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME, DB_PORT);

// Check connection
if ($conn->connect_error) {
    http_response_code(500);
    header('Content-Type: application/json');
    echo json_encode([
        'status' => false,
        'message' => 'Database connection failed: ' . $conn->connect_error,
        'error_details' => $conn->connect_error,
        'config' => [
            'host' => DB_HOST,
            'user' => DB_USER,
            'database' => DB_NAME,
            'port' => DB_PORT
        ]
    ]);
    exit();
}

// Set charset to utf8
$conn->set_charset("utf8");

// Close connection function
function closeConnection($connection) {
    if ($connection) {
        $connection->close();
    }
}

// Prepared statement helper
function executeQuery($conn, $query, $types = "", $params = []) {
    $stmt = $conn->prepare($query);
    if (!$stmt) {
        return [
            'success' => false,
            'error' => 'Prepare failed: ' . $conn->error
        ];
    }
    
    if (!empty($params)) {
        $stmt->bind_param($types, ...$params);
    }
    
    if (!$stmt->execute()) {
        return [
            'success' => false,
            'error' => 'Execute failed: ' . $stmt->error
        ];
    }
    
    return [
        'success' => true,
        'stmt' => $stmt
    ];
}
?>

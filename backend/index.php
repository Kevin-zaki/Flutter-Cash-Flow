<?php
// CashNote API Entry Point
header('Content-Type: application/json');

// CORS
if (isset($_SERVER['HTTP_ORIGIN'])) {
    header("Access-Control-Allow-Origin: {$_SERVER['HTTP_ORIGIN']}");
    header('Access-Control-Allow-Credentials: true');
}

header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

// Handle preflight
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Include config
require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/config/response.php';

// Get request info
$method = $_SERVER['REQUEST_METHOD'];
$request_uri = $_SERVER['REQUEST_URI'];

// Parse path - remove query string
$path = parse_url($request_uri, PHP_URL_PATH);

// Remove script path and base folder
$script_name = dirname($_SERVER['SCRIPT_NAME']);
if (strpos($path, $script_name) === 0) {
    $path = substr($path, strlen($script_name));
}

// Also handle .htaccess rewrite query parameter
if (isset($_GET['request'])) {
    $path = $_GET['request'];
}

// Clean path
$path = trim($path, '/');

// Split path into segments
$segments = array_filter(explode('/', $path));
$segments = array_values($segments); // Reindex array

$endpoint = $segments[0] ?? null;
$action = $segments[1] ?? null;
$id = $segments[2] ?? null;

// Debug (remove in production)
// error_log("Path: $path, Endpoint: $endpoint, Action: $action, Method: $method");

try {
    switch ($endpoint) {
        case 'auth':
            if ($action === 'register' && $method === 'POST') {
                require_once __DIR__ . '/controllers/AuthController.php';
                $controller = new AuthController($conn);
                echo $controller->register();
            } elseif ($action === 'login' && $method === 'POST') {
                require_once __DIR__ . '/controllers/AuthController.php';
                $controller = new AuthController($conn);
                echo $controller->login();
            } else {
                http_response_code(404);
                echo ApiResponse::error("Auth endpoint '$action' not found", 404);
            }
            break;

        case 'cashflow':
            require_once __DIR__ . '/controllers/CashFlowController.php';
            $controller = new CashFlowController($conn);
            
            if ($method === 'GET') {
                echo $controller->getCashFlows();
            } elseif ($method === 'POST') {
                echo $controller->addCashFlow();
            } elseif ($method === 'PUT' && $id) {
                echo $controller->updateCashFlow($id);
            } elseif ($method === 'DELETE' && $id) {
                echo $controller->deleteCashFlow($id);
            } else {
                http_response_code(404);
                echo ApiResponse::error('CashFlow endpoint not found', 404);
            }
            break;

        case 'dashboard':
            require_once __DIR__ . '/controllers/DashboardController.php';
            $controller = new DashboardController($conn);
            
            if ($method === 'GET') {
                echo $controller->getDashboard();
            } else {
                http_response_code(404);
                echo ApiResponse::error('Dashboard endpoint not found', 404);
            }
            break;

        case '':
        case null:
            http_response_code(200);
            echo json_encode([
                'status' => true,
                'message' => 'CashNote API is running',
                'version' => '1.0.0',
                'endpoints' => [
                    'POST /auth/register' => 'Register new user',
                    'POST /auth/login' => 'Login user',
                    'GET /cashflow' => 'Get all cashflows',
                    'POST /cashflow' => 'Add new cashflow',
                    'PUT /cashflow/{id}' => 'Update cashflow',
                    'DELETE /cashflow/{id}' => 'Delete cashflow',
                    'GET /dashboard' => 'Get dashboard data'
                ]
            ]);
            break;

        default:
            http_response_code(404);
            echo ApiResponse::error("Endpoint '$endpoint' not found", 404);
    }
} catch (Exception $e) {
    http_response_code(500);
    echo ApiResponse::error('Server error: ' . $e->getMessage(), 500);
    error_log("API Error: " . $e->getMessage());
} finally {
    if (isset($conn) && $conn) {
        $conn->close();
    }
}
?>

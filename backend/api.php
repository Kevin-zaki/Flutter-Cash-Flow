<?php
header('Content-Type: application/json');
require_once __DIR__ . '/config/cors.php';
require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/config/response.php';

$method = $_SERVER['REQUEST_METHOD'];
$path = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
$path = str_replace('/cashnote_api/api.php/', '', $path);
$path = str_replace('/cashnote_api/api.php', '', $path);
$path = trim($path, '/');

// Simple routing
$parts = explode('/', $path);
$endpoint = $parts[0] ?? '';
$action = $parts[1] ?? '';

try {
    switch ($endpoint) {
        case 'auth':
            require_once __DIR__ . '/controllers/AuthController.php';
            $controller = new AuthController($conn);
            
            if ($method === 'POST' && $action === 'register') {
                echo $controller->register();
            } elseif ($method === 'POST' && $action === 'login') {
                echo $controller->login();
            } else {
                echo ApiResponse::error('Endpoint not found', 404);
            }
            break;
            
        case 'cashflow':
            require_once __DIR__ . '/controllers/CashFlowController.php';
            $controller = new CashFlowController($conn);
            
            // No token validation - all operations work with user_id only
            if ($method === 'GET') {
                echo $controller->getCashFlows();
            } elseif ($method === 'POST') {
                echo $controller->addCashFlow();
            } elseif ($method === 'PUT' && !empty($action)) {
                echo $controller->updateCashFlow($action);
            } elseif ($method === 'DELETE' && !empty($action)) {
                echo $controller->deleteCashFlow($action);
            } else {
                echo ApiResponse::error('Endpoint not found', 404);
            }
            break;
            
        case 'dashboard':
            require_once __DIR__ . '/controllers/DashboardController.php';
            $controller = new DashboardController($conn);
            
            if ($method === 'GET') {
                echo $controller->getDashboard();
            } else {
                echo ApiResponse::error('Endpoint not found', 404);
            }
            break;
            
        default:
            echo ApiResponse::error('Endpoint not found', 404);
    }
} catch (Exception $e) {
    echo ApiResponse::error('Server error: ' . $e->getMessage(), 500);
} finally {
    closeConnection($conn);
}
?>

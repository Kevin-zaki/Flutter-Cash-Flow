<?php
// Test endpoint untuk debug
header('Content-Type: application/json');

$method = $_SERVER['REQUEST_METHOD'];
$path = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);

// Debug info
$debug = [
    'method' => $method,
    'path' => $path,
    'request_uri' => $_SERVER['REQUEST_URI'],
    'script_name' => $_SERVER['SCRIPT_NAME'],
    'php_self' => $_SERVER['PHP_SELF'],
    'parsed_path' => $path,
];

echo json_encode($debug, JSON_PRETTY_PRINT);
?>

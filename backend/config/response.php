<?php
// API Response Helper

class ApiResponse {
    public static function success($data = null, $message = "Success", $code = 200) {
        http_response_code($code);
        header('Content-Type: application/json');
        return json_encode([
            'status' => true,
            'message' => $message,
            'data' => $data
        ]);
    }
    
    public static function error($message = "Error", $code = 400) {
        http_response_code($code);
        header('Content-Type: application/json');
        return json_encode([
            'status' => false,
            'message' => $message,
            'data' => null
        ]);
    }
    
    public static function validationError($errors = [], $code = 422) {
        http_response_code($code);
        header('Content-Type: application/json');
        return json_encode([
            'status' => false,
            'message' => 'Validation error',
            'errors' => $errors
        ]);
    }
}

// Validation Helper
class Validator {
    public static function validateEmail($email) {
        return filter_var($email, FILTER_VALIDATE_EMAIL) !== false;
    }
    
    public static function validateRequired($value) {
        return !empty(trim($value));
    }
    
    public static function validateMinLength($value, $length) {
        return strlen($value) >= $length;
    }
    
    public static function validateNumeric($value) {
        return is_numeric($value) && $value > 0;
    }
}

// Input Helper
function getInput() {
    $input = file_get_contents('php://input');
    return json_decode($input, true) ?? [];
}

function getJsonInput() {
    return getInput();
}

// Auth Helper - Extract and validate user_id from Authorization Bearer token
function getUserIdFromToken() {
    $headers = getallheaders();
    $authHeader = $headers['Authorization'] ?? '';
    
    if (empty($authHeader)) {
        return null;
    }
    
    // Bearer format: user_id|timestamp|hash
    if (!preg_match('/Bearer\s+(.+)$/', $authHeader, $matches)) {
        return null;
    }
    
    $token = $matches[1];
    $parts = explode('|', $token);
    
    if (count($parts) !== 3) {
        return null;
    }
    
    $userId = $parts[0];
    $timestamp = $parts[1];
    $providedHash = $parts[2];
    
    // Validate token format
    if (!is_numeric($userId) || !is_numeric($timestamp)) {
        return null;
    }
    
    // Verify token hash
    $expectedHash = hash('sha256', $userId . $timestamp . 'cashnote_secret_key');
    if ($providedHash !== $expectedHash) {
        return null;
    }
    
    // Check if token is not too old (optional: token valid for 24 hours)
    $currentTime = time();
    $tokenAge = $currentTime - (int)$timestamp;
    if ($tokenAge > 86400) { // 24 hours
        return null;
    }
    
    return (int)$userId;
}
?>

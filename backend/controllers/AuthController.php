<?php
// AuthController - Handle Register & Login

class AuthController {
    private $conn;
    
    public function __construct($conn) {
        $this->conn = $conn;
    }
    
    public function register() {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            return ApiResponse::error('Method not allowed', 405);
        }
        
        $input = getJsonInput();
        
        // Validation
        $errors = [];
        
        if (empty($input['name']) || !Validator::validateRequired($input['name'])) {
            $errors['name'] = 'Name is required';
        }
        
        if (empty($input['email']) || !Validator::validateEmail($input['email'])) {
            $errors['email'] = 'Valid email is required';
        }
        
        if (empty($input['password']) || !Validator::validateMinLength($input['password'], 6)) {
            $errors['password'] = 'Password must be at least 6 characters';
        }
        
        if (!empty($errors)) {
            return ApiResponse::validationError($errors);
        }
        
        // Check if email already exists
        $stmt = $this->conn->prepare("SELECT id FROM users WHERE email = ?");
        $stmt->bind_param("s", $input['email']);
        $stmt->execute();
        $result = $stmt->get_result();
        
        if ($result->num_rows > 0) {
            return ApiResponse::error('Email already registered', 400);
        }
        
        // Hash password
        $hashedPassword = password_hash($input['password'], PASSWORD_BCRYPT);
        
        // Insert user
        $stmt = $this->conn->prepare("INSERT INTO users (name, email, password) VALUES (?, ?, ?)");
        $stmt->bind_param("sss", $input['name'], $input['email'], $hashedPassword);
        
        if ($stmt->execute()) {
            $userId = $this->conn->insert_id;
            
            return ApiResponse::success(
                [
                    'user_id' => $userId,
                    'name' => $input['name'],
                    'email' => $input['email']
                ],
                'Registration successful',
                201
            );
        } else {
            return ApiResponse::error('Registration failed', 500);
        }
    }
    
    public function login() {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            return ApiResponse::error('Method not allowed', 405);
        }
        
        $input = getJsonInput();
        
        // Validation
        $errors = [];
        
        if (empty($input['email']) || !Validator::validateEmail($input['email'])) {
            $errors['email'] = 'Valid email is required';
        }
        
        if (empty($input['password'])) {
            $errors['password'] = 'Password is required';
        }
        
        if (!empty($errors)) {
            return ApiResponse::validationError($errors);
        }
        
        // Get user
        $stmt = $this->conn->prepare("SELECT id, name, email, password FROM users WHERE email = ?");
        $stmt->bind_param("s", $input['email']);
        $stmt->execute();
        $result = $stmt->get_result();
        
        if ($result->num_rows === 0) {
            return ApiResponse::error('Invalid email or password', 401);
        }
        
        $user = $result->fetch_assoc();
        
        // Verify password
        if (!password_verify($input['password'], $user['password'])) {
            return ApiResponse::error('Invalid email or password', 401);
        }
        
        // Generate simple token (user_id|timestamp|hash)
        $token = $this->generateToken($user['id']);
        
        return ApiResponse::success(
            [
                'user_id' => $user['id'],
                'name' => $user['name'],
                'email' => $user['email'],
                'token' => $token
            ],
            'Login successful'
        );
    }
    
    private function generateToken($userId) {
        $timestamp = time();
        $hash = hash('sha256', $userId . $timestamp . 'cashnote_secret_key');
        return $userId . '|' . $timestamp . '|' . $hash;
    }
}
?>

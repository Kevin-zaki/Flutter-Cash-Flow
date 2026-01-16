<?php
// Database Setup Script - ONE TIME SETUP
// Run this once to create database and tables

error_reporting(E_ALL);
ini_set('display_errors', 1);

echo "\n========================================\n";
echo "   CashNote Database Setup\n";
echo "========================================\n\n";

// Connect to MySQL without selecting database
$conn = new mysqli('localhost', 'root', '', '', 3306);

if ($conn->connect_error) {
    die("❌ Connection failed: " . $conn->connect_error . "\n\n");
}

echo "✓ Connected to MySQL\n";

// Create Database
$sql = "CREATE DATABASE IF NOT EXISTS cashnote;";
if ($conn->query($sql) === TRUE) {
    echo "✓ Database 'cashnote' ready\n";
} else {
    die("❌ Error creating database: " . $conn->error . "\n");
}

// Select database
if (!$conn->select_db('cashnote')) {
    die("❌ Error selecting database: " . $conn->error . "\n");
}

echo "✓ Selected database 'cashnote'\n";

// Create Users Table
$sql = "CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;";

if ($conn->query($sql) === TRUE) {
    echo "✓ Table 'users' ready\n";
} else {
    die("❌ Error creating users table: " . $conn->error . "\n");
}

// Create Cash Flows Table
$sql = "CREATE TABLE IF NOT EXISTS cash_flows (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  type ENUM('income','expense') NOT NULL,
  category VARCHAR(100) NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  description TEXT,
  date DATE NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_user_date (user_id, date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;";

if ($conn->query($sql) === TRUE) {
    echo "✓ Table 'cash_flows' ready\n";
} else {
    die("❌ Error creating cash_flows table: " . $conn->error . "\n");
}

// Insert dummy users (IGNORE duplicates)
$sql = "INSERT IGNORE INTO users (id, name, email, password) VALUES
(1, 'John Doe', 'john@example.com', '\$2y\$10\$n9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWdeS86E36P4/eOm'),
(2, 'Jane Smith', 'jane@example.com', '\$2y\$10\$n9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWdeS86E36P4/eOm');";

if ($conn->query($sql) === TRUE) {
    echo "✓ Test users created (john@example.com, jane@example.com)\n";
} else {
    echo "⚠ Warning inserting users: " . $conn->error . "\n";
}

// Insert dummy cash flows
$sql = "INSERT IGNORE INTO cash_flows (user_id, type, category, amount, description, date) VALUES
(1, 'income', 'Salary', 5000000, 'Monthly salary', '2026-01-15'),
(1, 'expense', 'Food', 250000, 'Groceries', '2026-01-14'),
(2, 'income', 'Salary', 6000000, 'Monthly salary', '2026-01-15');";

if ($conn->query($sql) === TRUE) {
    echo "✓ Sample transactions created\n";
} else {
    echo "⚠ Warning inserting cash flows: " . $conn->error . "\n";
}

// Verify setup
$result = $conn->query("SELECT COUNT(*) as count FROM users");
$row = $result->fetch_assoc();
echo "\n✓ Total users in database: " . $row['count'] . "\n";

$result = $conn->query("SELECT COUNT(*) as count FROM cash_flows");
$row = $result->fetch_assoc();
echo "✓ Total transactions in database: " . $row['count'] . "\n";

$conn->close();

echo "\n========================================\n";
echo "   ✓ Database Setup Complete!\n";
echo "========================================\n";
echo "\nNext: Run PHP Server\n";
echo "cd backend && php -S localhost:8000\n\n";
?>

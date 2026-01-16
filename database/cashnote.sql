-- CashNote Database Schema
-- Database untuk aplikasi pencatat keuangan

CREATE DATABASE IF NOT EXISTS cashnote;
USE cashnote;

-- Table Users
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table Cash Flows
CREATE TABLE IF NOT EXISTS cash_flows (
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
);

-- Dummy Data - Users
INSERT INTO users (name, email, password) VALUES
('John Doe', 'john@example.com', '$2y$10$n9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWdeS86E36P4/eOm'),
('Jane Smith', 'jane@example.com', '$2y$10$n9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWdeS86E36P4/eOm');

-- Dummy Data - Cash Flows for John (user_id = 1)
INSERT INTO cash_flows (user_id, type, category, amount, description, date) VALUES
(1, 'income', 'Salary', 5000000, 'Monthly salary', '2026-01-15'),
(1, 'income', 'Freelance', 1500000, 'Project payment', '2026-01-10'),
(1, 'expense', 'Food', 250000, 'Groceries at supermarket', '2026-01-14'),
(1, 'expense', 'Transportation', 150000, 'Gas & parking', '2026-01-13'),
(1, 'expense', 'Utilities', 500000, 'Electricity, water, internet', '2026-01-12'),
(1, 'expense', 'Entertainment', 300000, 'Movie and dinner', '2026-01-11');

-- Dummy Data - Cash Flows for Jane (user_id = 2)
INSERT INTO cash_flows (user_id, type, category, amount, description, date) VALUES
(2, 'income', 'Salary', 6000000, 'Monthly salary', '2026-01-15'),
(2, 'expense', 'Food', 300000, 'Restaurant and cafe', '2026-01-14'),
(2, 'expense', 'Shopping', 800000, 'Clothing and accessories', '2026-01-13'),
(2, 'income', 'Bonus', 2000000, 'Performance bonus', '2026-01-10');

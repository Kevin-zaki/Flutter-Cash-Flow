<?php
// DashboardController - Get financial summary

class DashboardController {
    private $conn;
    
    public function __construct($conn) {
        $this->conn = $conn;
    }
    
    public function getDashboard() {
        if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
            return ApiResponse::error('Method not allowed', 405);
        }
        
        // Get user_id from query parameter
        $userId = $_GET['user_id'] ?? null;
        
        if (empty($userId)) {
            return ApiResponse::error('user_id required', 422);
        }
        
        // Get total income
        $stmt = $this->conn->prepare("
            SELECT COALESCE(SUM(amount), 0) as total
            FROM cash_flows
            WHERE user_id = ? AND type = 'income'
        ");
        $stmt->bind_param("i", $userId);
        $stmt->execute();
        $incomeResult = $stmt->get_result()->fetch_assoc();
        $totalIncome = (float)$incomeResult['total'];
        
        // Get total expense
        $stmt = $this->conn->prepare("
            SELECT COALESCE(SUM(amount), 0) as total
            FROM cash_flows
            WHERE user_id = ? AND type = 'expense'
        ");
        $stmt->bind_param("i", $userId);
        $stmt->execute();
        $expenseResult = $stmt->get_result()->fetch_assoc();
        $totalExpense = (float)$expenseResult['total'];
        
        // Calculate balance
        $balance = $totalIncome - $totalExpense;
        
        // Get recent transactions
        $stmt = $this->conn->prepare("
            SELECT id, type, category, amount, description, date, created_at
            FROM cash_flows
            WHERE user_id = ?
            ORDER BY date DESC
            LIMIT 5
        ");
        $stmt->bind_param("i", $userId);
        $stmt->execute();
        $result = $stmt->get_result();
        
        $recentTransactions = [];
        while ($row = $result->fetch_assoc()) {
            $recentTransactions[] = $row;
        }
        
        return ApiResponse::success(
            [
                'total_income' => $totalIncome,
                'total_expense' => $totalExpense,
                'balance' => $balance,
                'recent_transactions' => $recentTransactions
            ],
            'Dashboard data retrieved successfully'
        );
    }
}
?>

<?php
class CashFlowController {
    private $conn;

    public function __construct($conn) {
        $this->conn = $conn;
    }

    private function getUserIdFromBody() {
        $input = getJsonInput();
        return isset($input['user_id']) ? (int)$input['user_id'] : null;
    }

    // ================= GET =================
    public function getCashFlows() {
        $userId = $_GET['user_id'] ?? null;
        if (!$userId) {
            return ApiResponse::error('user_id required', 422);
        }

        $stmt = $this->conn->prepare("
            SELECT id, type, category, amount, description, date, created_at
            FROM cash_flows
            WHERE user_id = ?
            ORDER BY date DESC
        ");
        $stmt->bind_param("i", $userId);
        $stmt->execute();

        $result = $stmt->get_result();
        $data = [];

        while ($row = $result->fetch_assoc()) {
            $data[] = $row;
        }

        return ApiResponse::success($data, 'Cash flows retrieved');
    }

    // ================= ADD =================
    public function addCashFlow() {
        $input = getJsonInput();
        $userId = $input['user_id'] ?? null;

        if (!$userId) {
            return ApiResponse::error('user_id required', 422);
        }

        $required = ['type','category','amount','date'];
        foreach ($required as $field) {
            if (empty($input[$field])) {
                return ApiResponse::error("Field $field is required", 422);
            }
        }

        if (!is_numeric($input['amount'])) {
            return ApiResponse::error('Amount must be numeric', 422);
        }

        $stmt = $this->conn->prepare(
            "INSERT INTO cash_flows (user_id, type, category, amount, description, date) VALUES (?, ?, ?, ?, ?, ?)"
        );
        $amount = (float)$input['amount'];
        $description = isset($input['description']) ? $input['description'] : null;
        $stmt->bind_param(
            "issdss",
            $userId,
            $input['type'],
            $input['category'],
            $amount,
            $description,
            $input['date']
        );

        if ($stmt->execute()) {
            $newId = $this->conn->insert_id;
            // Ambil data cashflow yang baru saja ditambahkan
            $getStmt = $this->conn->prepare("SELECT id, user_id, type, category, amount, description, date, created_at, updated_at FROM cash_flows WHERE id = ?");
            $getStmt->bind_param("i", $newId);
            $getStmt->execute();
            $result = $getStmt->get_result();
            $cashflow = $result->fetch_assoc();
            return ApiResponse::success($cashflow, 'Cash flow added', 201);
        } else {
            return ApiResponse::error('Insert failed: ' . $stmt->error, 500);
        }
    }

    // ================= UPDATE =================
    public function updateCashFlow($id) {
        $input = getJsonInput();
        $userId = $input['user_id'] ?? null;

        if (!$userId) {
            return ApiResponse::error('user_id required', 422);
        }

        $stmt = $this->conn->prepare("
            UPDATE cash_flows
            SET type=?, category=?, amount=?, description=?, date=?
            WHERE id=? AND user_id=?
        ");
        $stmt->bind_param(
            "ssdssii",
            $input['type'],
            $input['category'],
            $input['amount'],
            $input['description'],
            $input['date'],
            $id,
            $userId
        );

        if ($stmt->execute()) {
            return ApiResponse::success(null, 'Updated');
        }

        return ApiResponse::error('Update failed', 500);
    }

    // ================= DELETE =================
    public function deleteCashFlow($id) {
        $input = getJsonInput();
        $userId = $input['user_id'] ?? null;

        if (!$userId) {
            return ApiResponse::error('user_id required', 422);
        }

        $stmt = $this->conn->prepare("
            DELETE FROM cash_flows WHERE id=? AND user_id=?
        ");
        $stmt->bind_param("ii", $id, $userId);

        if ($stmt->execute()) {
            return ApiResponse::success(null, 'Deleted');
        }

        return ApiResponse::error('Delete failed', 500);
    }
}

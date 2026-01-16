import 'package:flutter/material.dart';
import '../models/cash_flow.dart';
import '../services/api_service.dart';

class CashFlowProvider extends ChangeNotifier {
  List<CashFlow> _cashFlows = [];
  bool _isLoading = false;
  String? _error;
  final ApiService _apiService = ApiService();

  List<CashFlow> get cashFlows => _cashFlows;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCashFlows(int userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _apiService.getCashFlows(userId: userId);
      if (response.status) {
        _cashFlows = response.data ?? [];
        _error = null;
      } else {
        _error = response.message;
        _cashFlows = [];
      }
    } catch (e) {
      _error = 'Failed to fetch cash flows: ${e.toString()}';
      _cashFlows = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addCashFlow(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _apiService.addCashFlow(
        userId: data['user_id'] ?? 1,
        type: data['type'] ?? 'income',
        category: data['category'] ?? '',
        amount: data['amount'] ?? 0.0,
        date: data['date'] ?? '',
        description: data['description'],
      );
      if (response.status) {
        await fetchCashFlows(data['user_id'] ?? 1);
        return true;
      }
      _error = response.message;
      return false;
    } catch (e) {
      _error = 'Failed to add cash flow: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateCashFlow(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _apiService.updateCashFlow(
        cashFlowId: data['id'] ?? 0,
        userId: data['user_id'] ?? 1,
        type: data['type'],
        category: data['category'],
        amount: data['amount'],
        description: data['description'],
        date: data['date'],
      );
      if (response.status) {
        await fetchCashFlows(data['user_id'] ?? 1);
        return true;
      }
      _error = response.message;
      return false;
    } catch (e) {
      _error = 'Failed to update cash flow: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteCashFlow(int id, int userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _apiService.deleteCashFlow(
        cashFlowId: id,
        userId: userId,
      );
      if (response.status) {
        await fetchCashFlows(userId);
        return true;
      }
      _error = response.message;
      return false;
    } catch (e) {
      _error = 'Failed to delete cash flow: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

import 'package:dio/dio.dart';
import '../models/cash_flow.dart';
import '../models/api_response.dart';

class ApiService {
  // Laragon server - accessible from Android emulator at 10.0.2.2
  static const String baseUrl = "http://10.0.2.2/cashnote_api";
  late Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        contentType: 'application/json',
      ),
    );
    
    // Add logging interceptor for debugging
    _dio.interceptors.add(LoggingInterceptor());
  }

  // Auth Endpoints
  /// Register new user
  /// POST /auth/register
  Future<ApiResponse<Map<String, dynamic>>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
        },
      );
      final jsonResponse = response.data as Map<String, dynamic>;
      return ApiResponse(
        status: jsonResponse['status'] ?? false,
        message: jsonResponse['message'] ?? '',
        data: jsonResponse['data'] as Map<String, dynamic>?,
      );
    } on DioException catch (e) {
      return ApiResponse(
        status: false,
        message: _handleError(e),
      );
    }
  }

  /// Login user
  /// POST /auth/login
  Future<ApiResponse<Map<String, dynamic>>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );
      final jsonResponse = response.data as Map<String, dynamic>;
      return ApiResponse(
        status: jsonResponse['status'] ?? false,
        message: jsonResponse['message'] ?? '',
        data: jsonResponse['data'] as Map<String, dynamic>?,
      );
    } on DioException catch (e) {
      return ApiResponse(
        status: false,
        message: _handleError(e),
      );
    }
  }

  /// Get all cash flows for user
  /// GET /cashflow
  Future<ApiResponse<List<CashFlow>>> getCashFlows({required int userId}) async {
    try {
      final response = await _dio.get(
        '/cashflow',
        queryParameters: {'user_id': userId},
      );
      final jsonResponse = response.data as Map<String, dynamic>;
      List<CashFlow> cashFlows = [];
      if (jsonResponse['data'] != null) {
        final dataList = jsonResponse['data'] as List;
        cashFlows = dataList.map((item) => CashFlow.fromJson(item as Map<String, dynamic>)).toList();
      }
      return ApiResponse(
        status: jsonResponse['status'] ?? false,
        message: jsonResponse['message'] ?? '',
        data: cashFlows,
      );
    } on DioException catch (e) {
      return ApiResponse(
        status: false,
        message: _handleError(e),
        data: [],
      );
    }
  }

  /// Add new cash flow
  /// POST /cashflow
  Future<ApiResponse<CashFlow>> addCashFlow({
    required int userId,
    required String type,
    required String category,
    required double amount,
    required String date,
    String? description,
  }) async {
    try {
      final response = await _dio.post(
        '/cashflow',
        data: {
          'user_id': userId,
          'type': type,
          'category': category,
          'amount': amount,
          'description': description ?? '',
          'date': date,
        },
      );
      final jsonResponse = response.data as Map<String, dynamic>;
      CashFlow? cashFlow;
      if (jsonResponse['data'] != null) {
        cashFlow = CashFlow.fromJson(jsonResponse['data'] as Map<String, dynamic>);
      }
      return ApiResponse(
        status: jsonResponse['status'] ?? false,
        message: jsonResponse['message'] ?? '',
        data: cashFlow,
      );
    } on DioException catch (e) {
      return ApiResponse(
        status: false,
        message: _handleError(e),
      );
    }
  }

  /// Update cash flow
  /// PUT /cashflow/{id}
  Future<ApiResponse<void>> updateCashFlow({
    required int cashFlowId,
    required int userId,
    String? type,
    String? category,
    double? amount,
    String? description,
    String? date,
  }) async {
    try {
      final Map<String, dynamic> data = {'user_id': userId};
      if (type != null) data['type'] = type;
      if (category != null) data['category'] = category;
      if (amount != null) data['amount'] = amount;
      if (description != null) data['description'] = description;
      if (date != null) data['date'] = date;
      final response = await _dio.put(
        '/cashflow/$cashFlowId',
        data: data,
      );
      final jsonResponse = response.data as Map<String, dynamic>;
      return ApiResponse(
        status: jsonResponse['status'] ?? false,
        message: jsonResponse['message'] ?? '',
      );
    } on DioException catch (e) {
      return ApiResponse(
        status: false,
        message: _handleError(e),
      );
    }
  }

  /// Delete cash flow
  /// DELETE /cashflow/{id}
  Future<ApiResponse<void>> deleteCashFlow({
    required int cashFlowId,
    required int userId,
  }) async {
    try {
      final response = await _dio.delete(
        '/cashflow/$cashFlowId',
        data: {'user_id': userId},
      );
      final jsonResponse = response.data as Map<String, dynamic>;
      return ApiResponse(
        status: jsonResponse['status'] ?? false,
        message: jsonResponse['message'] ?? '',
      );
    } on DioException catch (e) {
      return ApiResponse(
        status: false,
        message: _handleError(e),
      );
    }
  }

  // Dashboard Endpoint

  /// Get dashboard data (total income, expense, balance)
  /// GET /dashboard
  Future<ApiResponse<Map<String, dynamic>>> getDashboard({required int userId}) async {
    try {
      final response = await _dio.get(
        '/dashboard',
        queryParameters: {'user_id': userId},
      );
      final jsonResponse = response.data as Map<String, dynamic>;
      return ApiResponse(
        status: jsonResponse['status'] ?? false,
        message: jsonResponse['message'] ?? '',
        data: jsonResponse['data'] as Map<String, dynamic>?,
      );
    } on DioException catch (e) {
      return ApiResponse(
        status: false,
        message: _handleError(e),
      );
    }
  }

  // Error Handler
  String _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout';
      case DioExceptionType.sendTimeout:
        return 'Send timeout';
      case DioExceptionType.receiveTimeout:
        return 'Receive timeout';
      case DioExceptionType.badResponse:
        return 'Bad response: ${error.response?.statusCode}';
      case DioExceptionType.badCertificate:
        return 'Bad certificate';
      case DioExceptionType.cancel:
        return 'Request cancelled';
      case DioExceptionType.unknown:
        return error.message ?? 'Unknown error occurred';
      default:
        return 'An error occurred';
    }
  }
}
// Logging Interceptor for debugging
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    print('>>> REQUEST');
    print('URL: ${options.baseUrl}${options.path}');
    print('Method: ${options.method}');
    print('Headers: ${options.headers}');
    if (options.data != null) {
      print('Body: ${options.data}');
    }
    return super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    print('<<< RESPONSE');
    print('Status: ${response.statusCode}');
    print('Data: ${response.data}');
    return super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    print('!!! ERROR');
    print('Status: ${err.response?.statusCode}');
    print('Message: ${err.message}');
    print('Response: ${err.response?.data}');
    return super.onError(err, handler);
  }
}
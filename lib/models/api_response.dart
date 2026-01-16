class ApiResponse<T> {
  final bool status;
  final String message;
  final T? data;
  final Map<String, dynamic>? errors;

  ApiResponse({
    required this.status,
    required this.message,
    this.data,
    this.errors,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(dynamic)? dataParser) {
    return ApiResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null && dataParser != null ? dataParser(json['data']) : null,
      errors: json['errors'] as Map<String, dynamic>?,
    );
  }

  @override
  String toString() => 'ApiResponse(status: $status, message: $message)';
}

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonData,
  ) {
    return ApiResponse(
      success: json['status'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null && fromJsonData != null
          ? fromJsonData(json['data'] as dynamic)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': success,
      'message': message,
      'data': data,
    };
  }
}
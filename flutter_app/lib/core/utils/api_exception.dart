/// Custom exception for API errors
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';

  /// Factory for network errors
  factory ApiException.networkError() {
    return ApiException(
      message: 'Tarmoq xatosi. Internetga ulanishni tekshiring.',
      statusCode: null,
    );
  }

  /// Factory for timeout errors
  factory ApiException.timeout() {
    return ApiException(
      message: 'So\'rov vaqti tugadi. Qaytadan urinib ko\'ring.',
      statusCode: 408,
    );
  }

  /// Factory for unauthorized errors
  factory ApiException.unauthorized() {
    return ApiException(
      message: 'Avtorizatsiya xatosi. Qaytadan kiring.',
      statusCode: 401,
    );
  }

  /// Factory for server errors
  factory ApiException.serverError([String? customMessage]) {
    return ApiException(
      message: customMessage ?? 'Server xatosi. Keyinroq urinib ko\'ring.',
      statusCode: 500,
    );
  }

  /// Factory for validation errors
  factory ApiException.validationError(String message) {
    return ApiException(
      message: message,
      statusCode: 400,
    );
  }

  /// Factory for not found errors
  factory ApiException.notFound([String? resource]) {
    return ApiException(
      message:
          resource != null ? '$resource topilmadi.' : 'Ma\'lumot topilmadi.',
      statusCode: 404,
    );
  }

  /// Parse error from response data
  factory ApiException.fromResponse(int? statusCode, dynamic data) {
    String message = 'Noma\'lum xato yuz berdi.';

    if (data is Map<String, dynamic>) {
      // Try to extract error message from various formats
      if (data.containsKey('detail')) {
        message = data['detail'].toString();
      } else if (data.containsKey('message')) {
        message = data['message'].toString();
      } else if (data.containsKey('error')) {
        message = data['error'].toString();
      } else if (data.containsKey('non_field_errors')) {
        final errors = data['non_field_errors'];
        if (errors is List && errors.isNotEmpty) {
          message = errors.first.toString();
        }
      } else {
        // Try to get first field error
        final firstKey = data.keys.firstOrNull;
        if (firstKey != null) {
          final value = data[firstKey];
          if (value is List && value.isNotEmpty) {
            message = '$firstKey: ${value.first}';
          } else {
            message = '$firstKey: $value';
          }
        }
      }
    } else if (data is String) {
      message = data;
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
      data: data,
    );
  }
}

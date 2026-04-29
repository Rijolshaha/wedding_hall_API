import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/api_constants.dart';
import '../../core/utils/api_exception.dart';
import '../../core/utils/token_storage.dart';

/// Dio HTTP client with JWT authentication interceptor
class DioClient {
  static Dio? _dio;
  static bool _isRefreshing = false;
  static final List<Function> _refreshCallbacks = [];

  /// Get configured Dio instance
  static Dio get instance {
    if (_dio == null) {
      _dio = Dio(
        BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          connectTimeout: ApiConstants.connectTimeout,
          receiveTimeout: ApiConstants.receiveTimeout,
          sendTimeout: ApiConstants.sendTimeout,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      // Add interceptors
      _dio!.interceptors.add(_AuthInterceptor());
      _dio!.interceptors.add(_ErrorInterceptor());
      _dio!.interceptors.add(_LoggingInterceptor());
    }
    return _dio!;
  }

  /// Reset Dio instance (useful for testing)
  static void reset() {
    _dio = null;
    _isRefreshing = false;
    _refreshCallbacks.clear();
  }
}

/// Authentication interceptor for JWT tokens
class _AuthInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth header for login and register endpoints
    if (options.path == ApiConstants.login ||
        options.path == ApiConstants.register ||
        options.path == ApiConstants.tokenRefresh) {
      return handler.next(options);
    }

    // Add access token to headers
    final accessToken = await TokenStorage.getAccessToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle 401 Unauthorized - token expired
    if (err.response?.statusCode == 401) {
      // Try to refresh token
      final refreshed = await _refreshToken();
      if (refreshed) {
        // Retry original request with new token
        try {
          final response = await _retry(err.requestOptions);
          return handler.resolve(response);
        } catch (e) {
          return handler.next(err);
        }
      } else {
        // Refresh failed, clear tokens and redirect to login
        await TokenStorage.clearTokens();
        return handler.next(err);
      }
    }

    handler.next(err);
  }

  /// Refresh access token using refresh token
  Future<bool> _refreshToken() async {
    // Prevent multiple simultaneous refresh requests
    if (DioClient._isRefreshing) {
      // Wait for ongoing refresh to complete
      await Future.delayed(const Duration(milliseconds: 100));
      return await TokenStorage.isAuthenticated();
    }

    DioClient._isRefreshing = true;

    try {
      final refreshToken = await TokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        return false;
      }

      final response = await DioClient.instance.post(
        ApiConstants.tokenRefresh,
        data: {'refresh': refreshToken},
      );

      if (response.statusCode == 200) {
        final newAccessToken = response.data['access'] as String?;
        if (newAccessToken != null) {
          await TokenStorage.saveAccessToken(newAccessToken);

          // If new refresh token provided, save it
          final newRefreshToken = response.data['refresh'] as String?;
          if (newRefreshToken != null) {
            await TokenStorage.saveRefreshToken(newRefreshToken);
          }

          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    } finally {
      DioClient._isRefreshing = false;
    }
  }

  /// Retry failed request with new token
  Future<Response> _retry(RequestOptions requestOptions) async {
    final accessToken = await TokenStorage.getAccessToken();
    requestOptions.headers['Authorization'] = 'Bearer $accessToken';

    final options = Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );

    return DioClient.instance.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }
}

/// Error interceptor to transform Dio errors to ApiException
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (kDebugMode) {
      debugPrint(
        '❌ DIO RAW ERROR => type: ${err.type}, uri: ${err.requestOptions.uri}, error: ${err.error}, message: ${err.message}',
      );
    }

    // Retry once with a fallback base URL (https <-> http / IP) on connectivity problems.
    // Note: sometimes the device reports DNS/handshake issues as connectionTimeout, not connectionError.
    if ((err.type == DioExceptionType.connectionError ||
            err.type == DioExceptionType.connectionTimeout) &&
        err.requestOptions.extra['fallbackRetried'] != true) {
      final currentBaseUrl = err.requestOptions.baseUrl;
      final candidates = ApiConstants.fallbackBaseUrls;
      final fallback = candidates.firstWhere(
        (url) => url != currentBaseUrl,
        orElse: () => currentBaseUrl,
      );

      if (fallback != currentBaseUrl) {
        final originalPath = err.requestOptions.path;
        final targetPath = originalPath.startsWith('http://') ||
                originalPath.startsWith('https://')
            ? originalPath
            : '$fallback$originalPath';

        final retryHeaders = Map<String, dynamic>.from(err.requestOptions.headers);
        retryHeaders.remove('host');

        try {
          final response = await DioClient.instance.request(
            targetPath,
            data: err.requestOptions.data,
            queryParameters: err.requestOptions.queryParameters,
            options: Options(
              method: err.requestOptions.method,
              headers: retryHeaders,
              responseType: err.requestOptions.responseType,
              contentType: err.requestOptions.contentType,
              sendTimeout: err.requestOptions.sendTimeout,
              receiveTimeout: err.requestOptions.receiveTimeout,
              extra: {
                ...err.requestOptions.extra,
                'fallbackRetried': true,
              },
            ),
          );
          return handler.resolve(response);
        } catch (_) {
          // Continue to default error mapping below.
        }
      }

      // DNS fallback: if domain lookup fails on device, retry via backend IP
      // and keep original Host header expected by backend.
      final ipFallbackUri =
          ApiConstants.buildIpFallbackUri(err.requestOptions.uri);
      if (ipFallbackUri != null) {
        final retryHeaders = Map<String, dynamic>.from(err.requestOptions.headers);
        retryHeaders['Host'] = ApiConstants.backendHost;

        try {
          final response = await DioClient.instance.requestUri(
            ipFallbackUri,
            data: err.requestOptions.data,
            options: Options(
              method: err.requestOptions.method,
              headers: retryHeaders,
              responseType: err.requestOptions.responseType,
              contentType: err.requestOptions.contentType,
              sendTimeout: err.requestOptions.sendTimeout,
              receiveTimeout: err.requestOptions.receiveTimeout,
              extra: {
                ...err.requestOptions.extra,
                'fallbackRetried': true,
                'dnsIpFallback': true,
              },
            ),
          );
          return handler.resolve(response);
        } catch (_) {
          // Continue to default error mapping below.
        }
      }
    }

    ApiException apiException;

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        apiException = ApiException.timeout();
        break;

      case DioExceptionType.connectionError:
        apiException = ApiException.networkError();
        break;

      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        final data = err.response?.data;

        if (statusCode == 401) {
          apiException = ApiException.unauthorized();
        } else if (statusCode == 404) {
          apiException = ApiException.notFound();
        } else if (statusCode != null && statusCode >= 500) {
          apiException = ApiException.serverError();
        } else {
          apiException = ApiException.fromResponse(statusCode, data);
        }
        break;

      case DioExceptionType.cancel:
        apiException = ApiException(
          message: 'So\'rov bekor qilindi.',
          statusCode: null,
        );
        break;

      default:
        apiException = ApiException(
          message: err.message ?? 'Noma\'lum xato yuz berdi.',
          statusCode: null,
        );
    }

    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: apiException,
        response: err.response,
        type: err.type,
      ),
    );
  }
}

/// Logging interceptor for debugging
class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('🌐 REQUEST[${options.method}] => ${options.uri}');
      debugPrint('Headers: ${options.headers}');
      if (options.data != null) {
        debugPrint('Data: ${options.data}');
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
          '✅ RESPONSE[${response.statusCode}] => ${response.requestOptions.uri}');
      debugPrint('Data: ${response.data}');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
          '❌ ERROR[${err.response?.statusCode}] => ${err.requestOptions.uri}');
      debugPrint('Message: ${err.message}');
      if (err.response?.data != null) {
        debugPrint('Data: ${err.response?.data}');
      }
    }
    handler.next(err);
  }
}

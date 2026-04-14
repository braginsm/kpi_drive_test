import 'package:dio/dio.dart';

class ApiClient {
  static const String _apiToken = String.fromEnvironment('API_TOKEN');
  final Dio dio;

  ApiClient({String baseUrl = 'https://api.dev.kpi-drive.ru/'})
    : dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers['Authorization'] = 'Bearer $_apiToken';

          return handler.next(options);
        },
      ),
    );

    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
      ),
    );

    dio.interceptors.add(ApiErrorInterceptor());
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await dio.get(path, queryParameters: queryParameters);
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> post(String path, {dynamic data}) async {
    try {
      return await dio.post(path, data: data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> put(String path, {dynamic data}) async {
    try {
      return await dio.put(path, data: data);
    } catch (e) {
      rethrow;
    }
  }
}

class ApiErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    String? customMessage;

    if (err.response?.data != null &&
        err.response?.data is Map<String, dynamic>) {
      final data = err.response!.data as Map<String, dynamic>;
      if (data['MESSAGES'] is Map<String, dynamic>) {
        final messages = data['MESSAGES'] as Map<String, dynamic>;
        if (messages['error'] is List &&
            (messages['error'] as List).isNotEmpty) {
          customMessage = (messages['error'] as List).join('\n');
        }
      }
    }

    if (customMessage != null) {
      final newErr = err.copyWith(message: customMessage);
      return handler.next(newErr);
    }

    return handler.next(err);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (response.data != null && response.data is Map<String, dynamic>) {
      final data = response.data as Map<String, dynamic>;
      if (data['MESSAGES'] is Map<String, dynamic>) {
        final messages = data['MESSAGES'] as Map<String, dynamic>;
        if (messages['error'] is List &&
            (messages['error'] as List).isNotEmpty) {
          final customMessage = (messages['error'] as List).join('\n');
          return handler.reject(
            DioException(
              requestOptions: response.requestOptions,
              response: response,
              message: customMessage,
              type: DioExceptionType.badResponse,
            ),
          );
        }
      }
    }
    return handler.next(response);
  }
}

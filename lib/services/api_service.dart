// lib/services/api_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../core/app_constants.dart';
import '../models/api_response_model.dart';
import 'storage_service.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final http.Client _client = http.Client();
  String? _token;

  Future<void> loadToken() async {
    _token = await StorageService.getToken();
  }

  void setAuthToken(String? token) {
    _token = token;
  }

  Map<String, String> _getHeaders() {
    return _token != null
        ? AppConstants.getAuthHeaders(_token!)
        : AppConstants.defaultHeaders;
  }

  Future<ApiResponse<Map<String, dynamic>>> get(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
      final response = await _client
          .get(
            uri,
            headers: headers ?? _getHeaders(),
          )
          .timeout(AppConstants.apiTimeout);

      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error(_handleError(e));
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
      final response = await _client
          .post(
            uri,
            headers: headers ?? _getHeaders(),
            body: body != null ? json.encode(body) : null,
          )
          .timeout(AppConstants.apiTimeout);

      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error(_handleError(e));
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> put(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
      final response = await _client
          .put(
            uri,
            headers: headers ?? _getHeaders(),
            body: body != null ? json.encode(body) : null,
          )
          .timeout(AppConstants.apiTimeout);

      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error(_handleError(e));
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
      final response = await _client
          .patch(
            uri,
            headers: headers ?? _getHeaders(),
            body: body != null ? json.encode(body) : null,
          )
          .timeout(AppConstants.apiTimeout);

      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error(_handleError(e));
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> delete(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
      final response = await _client
          .delete(
            uri,
            headers: headers ?? _getHeaders(),
          )
          .timeout(AppConstants.apiTimeout);

      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error(_handleError(e));
    }
  }

  ApiResponse<Map<String, dynamic>> _handleResponse(http.Response response) {
    try {
      final dynamic rawData = json.decode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        Map<String, dynamic> data;

        if (rawData is List) {
          data = {'data': rawData};
        } else if (rawData is Map<String, dynamic>) {
          data = rawData;
        } else {
          data = {'data': rawData};
        }

        return ApiResponse.success(
          data,
          message: data['mensaje'] ?? data['message'] ?? 'Success',
        );
      } else {
        String errorMessage = AppConstants.genericErrorMessage;

        if (rawData is Map<String, dynamic>) {
          errorMessage =
              rawData['error'] ?? rawData['mensaje'] ?? errorMessage;
        }

        return ApiResponse.error(
          errorMessage,
          message: 'Error ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse.error(
        '${AppConstants.genericErrorMessage}: ${response.body}',
        message: 'Parse Error',
      );
    }
  }

  String _handleError(dynamic error) {
    if (error is SocketException) {
      return AppConstants.networkErrorMessage;
    } else if (error is HttpException) {
      return 'HTTP Error: ${error.message}';
    } else {
      return error.toString();
    }
  }
}
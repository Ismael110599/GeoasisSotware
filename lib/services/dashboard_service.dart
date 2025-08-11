// lib/services/dashboard_service.dart
import 'package:flutter/foundation.dart';
import '../core/app_constants.dart';
import '../models/dashboard_metric_model.dart';
import 'api_service.dart';

class DashboardService {
  static final DashboardService _instance = DashboardService._internal();
  factory DashboardService() => _instance;
  DashboardService._internal();

  final ApiService _apiService = ApiService();

  Future<List<DashboardMetric>?> getMetrics() async {
    try {
      final response = await _apiService.get(
        AppConstants.dashboardEndpoint,
      );

      if (response.success && response.data != null) {
        final metricsData = response.data!['data'] ?? response.data;

        if (metricsData is List) {
          return metricsData
              .map((json) => DashboardMetric.fromJson(json))
              .toList();
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error getting metrics: $e');
      return null;
    }
  }

  Future<bool> updateMetric(String metric, num value) async {
    try {
      final response = await _apiService.post(
        AppConstants.dashboardEndpoint,
        body: {
          'metric': metric,
          'value': value,
        },
      );

      return response.success;
    } catch (e) {
      debugPrint('Error updating metric: $e');
      return false;
    }
  }
}
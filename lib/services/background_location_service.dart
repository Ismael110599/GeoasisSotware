// lib/services/background_location_service.dart
import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';
import 'package:geolocator/geolocator.dart';
import '../core/app_constants.dart';
import 'api_service.dart';
import 'storage_service.dart';

class BackgroundLocationService {
  static final BackgroundLocationService _instance =
      BackgroundLocationService._internal();
  factory BackgroundLocationService() => _instance;
  BackgroundLocationService._internal();

  static const String _taskName = "locationTrackingTask";
  final StorageService _storageService = StorageService();

  Future<void> initialize() async {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: kDebugMode,
    );
  }

  Future<void> startEventTracking(String eventoId) async {
    try {
      await _storageService.saveActiveEvent(eventoId);
      await _storageService.saveTrackingPaused(false);

      final token = await _storageService.getToken();

      await Workmanager().registerPeriodicTask(
        _taskName,
        _taskName,
        frequency: const Duration(seconds: AppConstants.trackingIntervalSeconds),
        initialDelay: const Duration(seconds: 10),
        inputData: {
          'action': 'trackLocation',
          'token': token,
        },
        existingWorkPolicy: ExistingWorkPolicy.replace,
      );

      debugPrint('📍 Background tracking started for event: $eventoId');
    } catch (e) {
      debugPrint('Error starting background tracking: $e');
    }
  }

  Future<void> stopEventTracking() async {
    try {
      await Workmanager().cancelByUniqueName(_taskName);
      await _storageService.clearActiveEvent();
      await _storageService.saveTrackingPaused(false);
      debugPrint('📍 Background tracking stopped');
    } catch (e) {
      debugPrint('Error stopping background tracking: $e');
    }
  }

  Future<void> pauseTracking() async {
    await _storageService.saveTrackingPaused(true);
    debugPrint('📍 Background tracking paused');
  }

  Future<void> resumeTracking() async {
    await _storageService.saveTrackingPaused(false);
    debugPrint('📍 Background tracking resumed');
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      debugPrint('📍 Background task executing: $task');

      if (inputData?['action'] == 'trackLocation') {
        await _trackUserLocation(inputData);
      }

      return Future.value(true);
    } catch (e) {
      debugPrint('❌ Error in background task: $e');
      return Future.value(false);
    }
  });
}

Future<void> _trackUserLocation(Map<String, dynamic>? inputData) async {
  final storageService = StorageService();
  final isPaused = await storageService.isTrackingPaused();
  if (isPaused) {
    debugPrint('📍 Tracking is paused. Skipping location update.');
    return;
  }

  final eventoId = await storageService.getActiveEvent();
  if (eventoId == null) {
    debugPrint('No active event to track. Stopping task.');
    await BackgroundLocationService().stopEventTracking();
    return;
  }

  try {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      debugPrint('❌ No location permissions in background.');
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      ),
    );

    final apiService = ApiService();
    final token = inputData?['token'];
    if (token != null) {
      apiService.setAuthToken(token);
    }

    final userId = await storageService.getUserId();
    if (userId == null) return;

    final response = await apiService.post(
      AppConstants.locationEndpoint,
      body: {
        'userId': userId,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'eventoId': eventoId,
        'backgroundUpdate': true,
      },
    );

    if (response.success) {
      debugPrint('📍 Location sent from background');
      final data = response.data;
      if (data != null && data['insideGeofence'] == false) {
        debugPrint('⚠️ User is outside the geofence.');
        // TODO: Implement notification logic here
      }
    } else {
      debugPrint('Error sending location from background: ${response.error}');
    }
  } catch (e) {
    debugPrint('❌ Error in background tracking: $e');
  }
}
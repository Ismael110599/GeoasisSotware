// lib/services/student_attendance_manager.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/attendance_state_model.dart';
import '../models/location_response_model.dart';
import '../models/attendance_policies_model.dart';
import '../models/evento_model.dart';
import 'permission_service.dart';
import 'notification_service.dart';
import 'storage_service.dart';
import 'asistencia_service.dart';
import '../core/app_constants.dart';

class StudentAttendanceManager {
  static final StudentAttendanceManager _instance =
      StudentAttendanceManager._internal();
  factory StudentAttendanceManager() => _instance;
  StudentAttendanceManager._internal();

  final PermissionService _permissionService = PermissionService();
  final NotificationService _notificationService = NotificationService();
  final StorageService _storageService = StorageService();
  final AsistenciaService _asistenciaService = AsistenciaService();

  final StreamController<AttendanceState> _stateController =
      StreamController<AttendanceState>.broadcast();

  AttendanceState _currentState = AttendanceState.initial();
  Timer? _trackingTimer;

  Stream<AttendanceState> get stateStream => _stateController.stream;
  AttendanceState get currentState => _currentState;

  Future<void> initialize() async {
    await _notificationService.initialize();
    final user = await _storageService.getUser();
    if (user != null) {
      _updateState(_currentState.copyWith(currentUser: user));
    }
  }

  Future<void> startEventTracking(Evento evento) async {
    try {
      final policies = AttendancePolicies.fromEvento(evento);
      _updateState(_currentState.copyWith(
        currentEvent: evento,
        policies: policies,
        trackingStatus: TrackingStatus.active,
        trackingStartTime: DateTime.now(),
      ));

      if (evento.id != null && evento.id!.isNotEmpty) {
        await _notificationService.showEventActiveNotification(
          eventName: evento.titulo,
          eventId: evento.id!,
        );
      }

      _startTrackingTimer();
      await _performLocationUpdate();
    } catch (e) {
      _updateState(_currentState.copyWith(
        trackingStatus: TrackingStatus.error,
        lastError: AppConstants.trackingStartErrorMessage,
      ));
    }
  }

  void _startTrackingTimer() {
    _trackingTimer?.cancel();
    _trackingTimer = Timer.periodic(
      const Duration(seconds: AppConstants.trackingIntervalSeconds),
      (_) => _performLocationUpdate(),
    );
  }

  Future<void> _performLocationUpdate() async {
    if (_currentState.currentEvent == null || _currentState.currentUser == null) {
      return;
    }

    try {
      final userPosition = await _permissionService.getCurrentLocation();
      if (userPosition != null) {
        _updateState(_currentState.copyWith(
          userLatitude: userPosition.latitude,
          userLongitude: userPosition.longitude,
          lastLocationUpdate: DateTime.now(),
        ));
      }
    } catch (e) {
      _updateState(_currentState.copyWith(
        lastError: AppConstants.locationUpdateErrorMessage,
      ));
    }
  }

  Future<void> stopTracking() async {
    _trackingTimer?.cancel();
    _trackingTimer = null;
    await _notificationService.clearAllNotifications();
    _updateState(_currentState.copyWith(
      trackingStatus: TrackingStatus.stopped,
    ));
  }

  Future<bool> registerAttendance() async {
    if (!_currentState.canAttemptAttendanceRegistration) {
      _updateState(_currentState.copyWith(
        lastError: AppConstants.attendanceRegistrationFailedMessage,
      ));
      return false;
    }

    try {
      final response = await _asistenciaService.registrarAsistencia(
        eventoId: _currentState.currentEvent!.id!,
        latitud: _currentState.userLatitude!,
        longitud: _currentState.userLongitude!,
      );

      if (response.success) {
        await _notificationService.showAttendanceRegisteredNotification(
          eventName: _currentState.currentEvent!.titulo,
        );
        _updateState(_currentState.copyWith(
          hasRegisteredAttendance: true,
          attendanceRegisteredTime: DateTime.now(),
        ));
        return true;
      } else {
        _updateState(_currentState.copyWith(lastError: response.error));
        return false;
      }
    } catch (e) {
      _updateState(_currentState.copyWith(
        lastError: AppConstants.genericErrorMessage,
      ));
      return false;
    }
  }

  void _updateState(AttendanceState newState) {
    _currentState = newState;
    _stateController.add(_currentState);
    if (AppConstants.enableDetailedLogging) {
      debugPrint('🎯 State updated: ${_currentState.statusText}');
    }
  }

  Future<void> dispose() async {
    await stopTracking();
    await _stateController.close();
  }
}
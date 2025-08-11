// DEPRECATED: This helper uses Timer.periodic and does not run tasks in a true background isolate. Use the `workmanager` package directly for background tasks.

//lib/utils/background_task_helper.dart
// 🎯 HELPER DE TAREAS EN BACKGROUND FASE A1.2 - Preparado para optimizaciones A1.3
import 'package:flutter/foundation.dart';
import 'dart:async';

@deprecated
class BackgroundTaskHelper {
  static final BackgroundTaskHelper _instance =
      BackgroundTaskHelper._internal();
  factory BackgroundTaskHelper() => _instance;
  BackgroundTaskHelper._internal();

  // ... (rest of the file)
}
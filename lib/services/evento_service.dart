// lib/services/evento_service.dart
import 'package:flutter/material.dart';
import '../models/evento_model.dart';
import '../models/api_response_model.dart';
import '../core/app_constants.dart';
import 'api_service.dart';

class EventoService {
  static final EventoService _instance = EventoService._internal();
  factory EventoService() => _instance;
  EventoService._internal();

  final ApiService _apiService = ApiService();

  Future<List<Evento>> obtenerEventos() async {
    try {
      final response = await _apiService.get(AppConstants.eventosEndpoint);

      if (response.success && response.data != null) {
        return _parseEventos(response.data);
      }

      debugPrint('❌ Non-successful response or null data');
      return <Evento>[];
    } catch (e) {
      debugPrint('❌ General error getting events: $e');
      return <Evento>[];
    }
  }

  List<Evento> _parseEventos(Map<String, dynamic> responseData) {
    final List<dynamic>? eventosList = _getEventosListFromResponse(responseData);

    if (eventosList == null) {
      return <Evento>[];
    }

    final List<Evento> eventos = <Evento>[];
    for (int i = 0; i < eventosList.length; i++) {
      final eventoData = eventosList[i];
      debugPrint('🔄 Processing event $i');

      if (eventoData is Map<String, dynamic>) {
        try {
          if (_isValidBackendEventData(eventoData)) {
            final eventoMapeado = _mapBackendToFlutter(eventoData);
            final evento = Evento.fromJson(eventoMapeado);
            eventos.add(evento);
            debugPrint('✅ Event parsed: ${evento.titulo}');
          } else {
            debugPrint('❌ Event $i does not have a valid backend structure');
          }
        } catch (e) {
          debugPrint('❌ Error parsing event $i: $e');
          debugPrint('❌ Problematic event data: $eventoData');
        }
      } else {
        debugPrint('❌ Element $i is not Map<String, dynamic>: ${eventoData.runtimeType}');
      }
    }

    debugPrint('🎯 Total events successfully parsed: ${eventos.length}');
    return eventos;
  }

  List<dynamic>? _getEventosListFromResponse(Map<String, dynamic> responseData) {
    if (responseData.containsKey('data') && responseData['data'] is List) {
      return responseData['data'];
    } else if (responseData.containsKey('eventos') &&
        responseData['eventos'] is List) {
      return responseData['eventos'];
    } else if (responseData is List) {
      return responseData as List<dynamic>;
    }
    return null;
  }

  bool _isValidBackendEventData(Map<String, dynamic> data) {
    final hasId = data.containsKey('_id') || data.containsKey('id');
    final hasNombre = data.containsKey('nombre') || data.containsKey('titulo');
    final hasFechas =
        data.containsKey('fechaInicio') || data.containsKey('horaInicio') || data.containsKey('fecha');

    return hasId && hasNombre && hasFechas;
  }

  Map<String, dynamic> _mapBackendToFlutter(Map<String, dynamic> backendData) {
    // ... (mapping logic remains the same)
    return backendData;
  }

  Future<Evento?> obtenerEventoPorId(String eventoId) async {
    try {
      final response =
          await _apiService.get('${AppConstants.eventosEndpoint}/$eventoId');

      if (response.success && response.data != null) {
        if (_isValidBackendEventData(response.data!)) {
          final eventoMapeado = _mapBackendToFlutter(response.data!);
          return Evento.fromJson(eventoMapeado);
        }
      }
      return null;
    } catch (e) {
      debugPrint('💥 Error getting event: $e');
      return null;
    }
  }

  Future<ApiResponse<Evento>> crearEvento({
    required String titulo,
    String? descripcion,
    required String tipo,
    required String lugar,
    required int capacidadMaxima,
    required double latitud,
    required double longitud,
    required DateTime fecha,
    required DateTime horaInicio,
    required DateTime horaFinal,
    double rangoPermitido = 100.0,
    int tiempoGracia = 10,
    int maximoSalidas = 3,
    int tiempoLimiteSalida = 15,
    bool verificacionContinua = true,
    bool requiereJustificacion = false,
  }) async {
    try {
      final body = {
        'nombre': titulo,
        'tipo': tipo,
        'lugar': lugar,
        'descripcion': descripcion ?? '',
        'capacidadMaxima': capacidadMaxima,
        'coordenadas': {
          'latitud': latitud,
          'longitud': longitud,
          'radio': rangoPermitido,
        },
        'fechaInicio': fecha.toIso8601String().split('T')[0],
        'fechaFin': fecha.toIso8601String().split('T')[0],
        'horaInicio': '${horaInicio.hour.toString().padLeft(2, '0')}:${horaInicio.minute.toString().padLeft(2, '0')}',
        'horaFin': '${horaFinal.hour.toString().padLeft(2, '0')}:${horaFinal.minute.toString().padLeft(2, '0')}',
        'politicasAsistencia': {
          'tiempoGracia': tiempoGracia,
          'maximoSalidas': maximoSalidas,
          'tiempoLimiteSalida': tiempoLimiteSalida,
          'verificacionContinua': verificacionContinua,
          'requiereJustificacion': requiereJustificacion,
        },
      };

      final response = await _apiService.post(
        '${AppConstants.eventosEndpoint}/crear',
        body: body,
      );

      if (response.success && response.data != null) {
        final eventoData = response.data!['evento'];
        if (eventoData != null) {
          final eventoMapeado = _mapBackendToFlutter(eventoData);
          final evento = Evento.fromJson(eventoMapeado);
          return ApiResponse.success(evento, message: response.message);
        }
      }

      return ApiResponse.error(
          response.error ?? AppConstants.eventCreationErrorMessage);
    } catch (e) {
      return ApiResponse.error(AppConstants.genericErrorMessage);
    }
  }

  Future<ApiResponse<Evento>> actualizarEvento(
    String eventoId,
    Map<String, dynamic> datosActualizados,
  ) async {
    try {
      final response = await _apiService.put(
        '${AppConstants.eventosEndpoint}/$eventoId',
        body: datosActualizados,
      );

      if (response.success && response.data != null) {
        final eventoData = response.data!['evento'];
        if (eventoData != null && _isValidBackendEventData(eventoData)) {
          final eventoMapeado = _mapBackendToFlutter(eventoData);
          final evento = Evento.fromJson(eventoMapeado);
          return ApiResponse.success(evento, message: response.message);
        }
      }

      return ApiResponse.error(
          response.error ?? AppConstants.eventUpdateErrorMessage);
    } catch (e) {
      return ApiResponse.error(AppConstants.genericErrorMessage);
    }
  }

  Future<bool> eliminarEvento(String eventoId) async {
    try {
      final response = await _apiService.delete(
        '${AppConstants.eventosEndpoint}/$eventoId',
      );
      return response.success;
    } catch (e) {
      debugPrint('💥 Error deleting event: $e');
      return false;
    }
  }
}
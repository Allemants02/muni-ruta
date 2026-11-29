import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/municipal_models.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.validationErrors});

  final String message;
  final int? statusCode;
  final Map<String, dynamic>? validationErrors;

  @override
  String toString() => message;
}

class MunicipalApi {
  MunicipalApi(this._preferences, {http.Client? client})
    : _client = client ?? http.Client();

  static const baseUrlKey = 'municipal_api_base_url';
  static const defaultBaseUrl = String.fromEnvironment(
    'MUNI_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api/v1',
  );

  final SharedPreferences _preferences;
  final http.Client _client;

  String get baseUrl => (_preferences.getString(baseUrlKey) ?? defaultBaseUrl)
      .replaceAll(RegExp(r'/+$'), '');

  Future<({String token, bool isCitizen})> loginAny({
    required String email,
    required String password,
    required String deviceName,
  }) async {
    try {
      return (
        token: await login(
          email: email,
          password: password,
          deviceName: deviceName,
        ),
        isCitizen: false,
      );
    } on ApiException catch (error) {
      if (error.statusCode != 401) rethrow;

      try {
        return (
          token: await loginCitizen(
            email: email,
            password: password,
            deviceName: deviceName,
          ),
          isCitizen: true,
        );
      } on ApiException catch (citizenError) {
        if (citizenError.statusCode != 401) rethrow;
        throw const ApiException(
          'Correo o contraseña incorrectos. Verifica tus datos e inténtalo nuevamente.',
          statusCode: 401,
        );
      }
    }
  }

  Future<String> login({
    required String email,
    required String password,
    required String deviceName,
  }) async {
    final response = await _request(
      'POST',
      'auth/login',
      body: {
        'email': email.trim(),
        'password': password,
        'device_name': deviceName,
      },
    );

    final token = response['access_token'];
    if (token is! String || token.isEmpty) {
      throw const ApiException('El servidor no devolvió un token de acceso.');
    }

    return token;
  }

  Future<String> loginCitizen({
    required String email,
    required String password,
    required String deviceName,
  }) async {
    final response = await _request(
      'POST',
      'citizen/auth/login',
      body: {
        'email': email.trim(),
        'password': password,
        'device_name': deviceName,
      },
    );
    return _accessToken(response);
  }

  Future<String> registerCitizen({
    required String dni,
    required String name,
    required String surnames,
    required String email,
    required String password,
    required int zoneId,
    required String deviceName,
  }) async {
    final response = await _request(
      'POST',
      'citizen/auth/register',
      body: {
        'dni': dni.trim(),
        'name': name.trim(),
        'surnames': surnames.trim(),
        'email': email.trim(),
        'password': password,
        'zone_id': zoneId,
        'device_name': deviceName,
      },
    );
    return _accessToken(response);
  }

  Future<CitizenProfile> citizenMe() async {
    final response = await _request('GET', 'citizen/auth/me');
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('No se pudo leer el perfil ciudadano.');
    }
    return CitizenProfile.fromJson(data);
  }

  Future<List<ServiceZone>> citizenZones() async {
    final response = await _request('GET', 'citizen/zones');
    return _asList(response['data']).map(ServiceZone.fromJson).toList();
  }

  Future<ServiceZone> locateCitizenZone({
    required double latitude,
    required double longitude,
  }) async {
    final response = await _request(
      'GET',
      'citizen/zones/locate',
      query: {'latitude': '$latitude', 'longitude': '$longitude'},
    );
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('No se pudo identificar la zona municipal.');
    }
    return ServiceZone.fromJson(data);
  }

  Future<void> updateCitizenZone(int zoneId) async {
    await _request('PUT', 'citizen/zone', body: {'zone_id': zoneId});
  }

  Future<List<ServiceSchedule>> citizenSchedules({
    int page = 1,
    DateTime? month,
  }) async {
    final query = <String, String>{'page': '$page'};
    if (month != null) {
      final startDate = DateTime(month.year, month.month);
      final endDate = DateTime(month.year, month.month + 1, 0);
      query['start_date'] = _dateParameter(startDate);
      query['end_date'] = _dateParameter(endDate);
    }
    final response = await _request('GET', 'citizen/schedules', query: query);
    return _schedules(response['data']);
  }

  Future<ServiceSchedule> citizenSchedule(int id) async {
    final response = await _request('GET', 'citizen/schedules/$id');
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException(
        'No se pudo leer el detalle de la programación.',
      );
    }
    return ServiceSchedule.fromJson(data);
  }

  Future<List<MunicipalTrip>> citizenTrips({int page = 1}) async {
    final response = await _request(
      'GET',
      'citizen/trips',
      query: {'page': '$page'},
    );
    return _tripList(response['data']);
  }

  Future<MunicipalTrip> citizenTrip(int id) async {
    final response = await _request('GET', 'citizen/trips/$id');
    return _tripFromResponse(response);
  }

  Future<void> rateCitizenTrip(
    int tripId, {
    required int rating,
    String? comment,
  }) async {
    await _request(
      'POST',
      'citizen/trips/$tripId/rating',
      body: {'rating': rating, 'comment': comment},
    );
  }

  Future<void> logoutCitizen() async {
    await _request('POST', 'citizen/auth/logout');
  }

  Future<Driver> me() async {
    final response = await _request('GET', 'auth/me');
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('No se pudo leer el perfil del conductor.');
    }
    return Driver.fromJson(data);
  }

  Future<void> logout() async {
    await _request('POST', 'auth/logout');
  }

  Future<List<ServiceSchedule>> todaySchedules() async {
    final response = await _request('GET', 'schedules/today');
    return _schedules(response['data']);
  }

  Future<List<ServiceSchedule>> schedules({int page = 1}) async {
    final response = await _request(
      'GET',
      'schedules',
      query: {'page': '$page'},
    );
    return _schedules(response['data']);
  }

  Future<ServiceSchedule> schedule(int id) async {
    final response = await _request('GET', 'schedules/$id');
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException(
        'No se pudo leer el detalle de la programación.',
      );
    }
    return ServiceSchedule.fromJson(data);
  }

  Future<void> recordAttendance(
    int scheduleId,
    List<Map<String, Object?>> attendance,
  ) async {
    await _request(
      'POST',
      'schedules/$scheduleId/attendance',
      body: {'attendance': attendance},
    );
  }

  Future<MunicipalTrip?> currentTrip() async {
    final response = await _request('GET', 'trips/current');
    final data = response['data'];
    return data is Map<String, dynamic> ? MunicipalTrip.fromJson(data) : null;
  }

  Future<MunicipalTrip> startTrip(
    int scheduleId, {
    required double latitude,
    required double longitude,
    double? accuracyMeters,
  }) async {
    final response = await _request(
      'POST',
      'schedules/$scheduleId/trips',
      body: _locationBody(latitude, longitude, accuracyMeters),
    );
    return _tripFromResponse(response);
  }

  Future<void> recordLocation(
    int tripId, {
    required double latitude,
    required double longitude,
    double? accuracyMeters,
  }) async {
    await _request(
      'POST',
      'trips/$tripId/locations',
      body: _locationBody(latitude, longitude, accuracyMeters),
    );
  }

  Future<MunicipalTrip> finishTrip(
    int tripId, {
    required double latitude,
    required double longitude,
    double? accuracyMeters,
  }) async {
    final response = await _request(
      'POST',
      'trips/$tripId/finish',
      body: _locationBody(latitude, longitude, accuracyMeters),
    );
    return _tripFromResponse(response);
  }

  Future<List<MunicipalTrip>> trips({int page = 1}) async {
    final response = await _request('GET', 'trips', query: {'page': '$page'});
    return _tripList(response['data']);
  }

  Future<MunicipalTrip> trip(int id) async {
    final response = await _request('GET', 'trips/$id');
    return _tripFromResponse(response);
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, Object?>? body,
  }) async {
    final uri = Uri.parse('$baseUrl/$path').replace(queryParameters: query);
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (_preferences.getString('session_token') case final String token)
        'Authorization': 'Bearer $token',
    };

    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 25));
      final response = await http.Response.fromStream(streamed);
      final decoded = _decode(response.body);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final validationErrors = decoded['errors'];
        throw ApiException(
          _errorMessage(decoded, response.statusCode),
          statusCode: response.statusCode,
          validationErrors: validationErrors is Map<String, dynamic>
              ? validationErrors
              : null,
        );
      }

      return decoded;
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(
        'No se pudo conectar con la municipalidad. Verifica la dirección del servidor y tu conexión.',
      );
    } on TimeoutException {
      throw const ApiException(
        'El servidor municipal tardó demasiado en responder. Inténtalo nuevamente.',
      );
    } on http.ClientException {
      throw const ApiException(
        'No se pudo conectar con la API municipal. Revisa la dirección del servidor.',
      );
    } on FormatException {
      throw const ApiException(
        'La dirección de la API o la respuesta del servidor no tiene un formato válido.',
      );
    } catch (error) {
      if (kDebugMode) debugPrint('MuniRuta API error: $error');
      rethrow;
    }
  }

  Map<String, dynamic> _decode(String body) {
    if (body.isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) return decoded;
    throw const FormatException('La respuesta de la API no es un objeto JSON.');
  }

  String _errorMessage(Map<String, dynamic> payload, int statusCode) {
    final message = payload['message'];
    if (message is String && message.isNotEmpty) return message;
    return 'No se pudo completar la solicitud (HTTP $statusCode).';
  }

  String _accessToken(Map<String, dynamic> response) {
    final token = response['access_token'];
    if (token is! String || token.isEmpty) {
      throw const ApiException('El servidor no devolvió un token de acceso.');
    }
    return token;
  }

  String _dateParameter(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  List<ServiceSchedule> _schedules(Object? value) =>
      _asList(value).map(ServiceSchedule.fromJson).toList();

  List<MunicipalTrip> _tripList(Object? value) =>
      _asList(value).map(MunicipalTrip.fromJson).toList();

  MunicipalTrip _tripFromResponse(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('No se pudo leer la información del recorrido.');
    }
    return MunicipalTrip.fromJson(data);
  }

  Map<String, Object?> _locationBody(
    double latitude,
    double longitude,
    double? accuracyMeters,
  ) => {
    'latitude': latitude,
    'longitude': longitude,
    ...?accuracyMeters == null
        ? null
        : <String, Object?>{'accuracy_meters': accuracyMeters},
    'recorded_at': DateTime.now().toIso8601String(),
  };

  List<Map<String, dynamic>> _asList(Object? value) {
    if (value is! List) return const [];
    return value.whereType<Map<String, dynamic>>().toList();
  }
}

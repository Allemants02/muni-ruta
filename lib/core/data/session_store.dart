import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../network/api_client.dart';
import '../models/municipal_models.dart';

class SessionStore {
  SessionStore._(this._preferences) {
    api = MunicipalApi(_preferences);
  }

  static const _tokenKey = 'session_token';
  static const _driverKey = 'session_driver';
  static const _citizenKey = 'session_citizen';
  static const _citizenModeKey = 'session_is_citizen';

  final SharedPreferences _preferences;
  late final MunicipalApi api;

  static Future<SessionStore> create() async {
    return SessionStore._(await SharedPreferences.getInstance());
  }

  String? get token => _preferences.getString(_tokenKey);

  Driver? get driver {
    final encoded = _preferences.getString(_driverKey);
    if (encoded == null) return null;

    return Driver.fromJson(jsonDecode(encoded) as Map<String, dynamic>);
  }

  CitizenProfile? get citizen {
    final encoded = _preferences.getString(_citizenKey);
    if (encoded == null) return null;

    return CitizenProfile.fromJson(jsonDecode(encoded) as Map<String, dynamic>);
  }

  bool get isCitizen => _preferences.getBool(_citizenModeKey) ?? false;

  String get apiBaseUrl =>
      _preferences.getString(MunicipalApi.baseUrlKey) ??
      MunicipalApi.defaultBaseUrl;

  Future<void> saveSession(String token, Driver driver) async {
    await _preferences.setString(_tokenKey, token);
    await _preferences.setBool(_citizenModeKey, false);
    await _preferences.remove(_citizenKey);
    await saveDriver(driver);
  }

  Future<void> saveCitizenSession(
    String token,
    CitizenProfile citizen,
  ) async {
    await _preferences.setString(_tokenKey, token);
    await _preferences.setBool(_citizenModeKey, true);
    await _preferences.remove(_driverKey);
    await saveCitizen(citizen);
  }

  Future<void> saveToken(String token, {bool isCitizen = false}) async {
    await _preferences.setString(_tokenKey, token);
    await _preferences.setBool(_citizenModeKey, isCitizen);
  }

  Future<void> saveDriver(Driver driver) async {
    await _preferences.setString(_driverKey, jsonEncode(driver.toJson()));
  }

  Future<void> saveCitizen(CitizenProfile citizen) async {
    await _preferences.setString(
      _citizenKey,
      jsonEncode({
        'id': citizen.id,
        'dni': citizen.dni,
        'name': citizen.name,
        'surnames': citizen.surnames,
        'email': citizen.email,
        'zone': citizen.zone == null
            ? null
            : {
                'id': citizen.zone!.id,
                'name': citizen.zone!.name,
                'department': citizen.zone!.department,
                'province': citizen.zone!.province,
                'district': citizen.zone!.district,
                'coordinates': citizen.zone!.coordinates,
              },
      }),
    );
  }

  Future<void> saveApiBaseUrl(String value) async {
    await _preferences.setString(MunicipalApi.baseUrlKey, value.trim());
  }

  Future<void> clear() async {
    await _preferences.remove(_tokenKey);
    await _preferences.remove(_driverKey);
    await _preferences.remove(_citizenKey);
    await _preferences.remove(_citizenModeKey);
  }
}

import 'package:geolocator/geolocator.dart';

class DeviceLocationException implements Exception {
  const DeviceLocationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DeviceLocation {
  const DeviceLocation._();

  static Future<Position> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const DeviceLocationException(
        'Activa la ubicación del dispositivo para usar esta función.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const DeviceLocationException(
        'Se necesita permiso de ubicación para mostrar tu posición.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const DeviceLocationException(
        'El permiso de ubicación está desactivado. Habilítalo en los ajustes de la aplicación.',
      );
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 18),
        ),
      );
    } on LocationServiceDisabledException {
      throw const DeviceLocationException(
        'Activa la ubicación del dispositivo para usar esta función.',
      );
    } on PermissionDeniedException {
      throw const DeviceLocationException(
        'No hay permiso para acceder a la ubicación del dispositivo.',
      );
    }
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rsu_movil/core/network/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('el acceso común identifica una cuenta de trabajador', () async {
    final paths = <String>[];
    final api = await _api((request) async {
      paths.add(request.url.path);
      return http.Response('{"access_token":"worker-token"}', 200);
    });

    final account = await api.loginAny(
      email: 'worker@example.test',
      password: 'secret',
      deviceName: 'test',
    );

    expect(account.token, 'worker-token');
    expect(account.isCitizen, isFalse);
    expect(paths, ['/api/v1/auth/login']);
  });

  test('el acceso común prueba ciudadano si no existe trabajador', () async {
    final paths = <String>[];
    final api = await _api((request) async {
      paths.add(request.url.path);
      if (request.url.path == '/api/v1/auth/login') {
        return http.Response('{"message":"Invalid credentials"}', 401);
      }
      return http.Response('{"access_token":"citizen-token"}', 200);
    });

    final account = await api.loginAny(
      email: 'citizen@example.test',
      password: 'secret',
      deviceName: 'test',
    );

    expect(account.token, 'citizen-token');
    expect(account.isCitizen, isTrue);
    expect(paths, ['/api/v1/auth/login', '/api/v1/citizen/auth/login']);
  });

  test('no intenta el otro acceso ante un error del servidor', () async {
    final paths = <String>[];
    final api = await _api((request) async {
      paths.add(request.url.path);
      return http.Response('{"message":"Server error"}', 500);
    });

    await expectLater(
      api.loginAny(
        email: 'worker@example.test',
        password: 'secret',
        deviceName: 'test',
      ),
      throwsA(
        isA<ApiException>().having(
          (error) => error.statusCode,
          'statusCode',
          500,
        ),
      ),
    );
    expect(paths, ['/api/v1/auth/login']);
  });
}

Future<MunicipalApi> _api(
  Future<http.Response> Function(http.Request request) handler,
) async {
  final preferences = await SharedPreferences.getInstance();
  return MunicipalApi(preferences, client: MockClient(handler));
}

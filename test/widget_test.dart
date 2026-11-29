// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rsu_movil/app.dart';
import 'package:rsu_movil/core/data/session_store.dart';

void main() {
  testWidgets('una sesión nueva muestra el acceso municipal', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final session = await SessionStore.create();

    await tester.pumpWidget(MuniRutaApp(session: session));
    await tester.pumpAndSettle();

    expect(find.text('MuniRuta'), findsOneWidget);
    expect(find.text('Tu ciudad, en\nmovimiento.'), findsOneWidget);
    expect(find.text('Acceso de trabajadores y ciudadanos'), findsOneWidget);
    expect(find.text('Ingresar a MuniRuta'), findsOneWidget);
    expect(find.text('Crear cuenta ciudadana'), findsOneWidget);
  });

  testWidgets('el formulario común abre el registro de ciudadano', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final session = await SessionStore.create();

    await tester.pumpWidget(MuniRutaApp(session: session));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Crear cuenta ciudadana'));
    await tester.tap(find.text('Crear cuenta ciudadana'));
    await tester.pumpAndSettle();

    expect(find.text('Registro de Ciudadano'), findsOneWidget);
    expect(find.text('Únete a RSU Ciudadano'), findsOneWidget);
    expect(find.text('DNI'), findsOneWidget);
  });
}

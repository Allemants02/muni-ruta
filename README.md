# MuniRuta · app móvil municipal

Aplicación Flutter para conductores y ciudadanos de los servicios municipales de recolección. Este repositorio contiene la app móvil/web; el backend Laravel se administra por separado y expone la API versionada en `/api/v1`.

## Abrir en Android Studio

1. Instala Flutter, Android Studio y el SDK de Android.
2. Desde Android Studio, abre la carpeta raíz de este repositorio (la que contiene `pubspec.yaml`).
3. Espera la sincronización de Flutter. En la terminal integrada ejecuta:

   ```powershell
   flutter pub get
   flutter doctor --android-licenses
   ```

4. En **Tools → Device Manager**, crea e inicia un emulador Android.
5. Inicia el backend Laravel y, desde la raíz de este repositorio, ejecuta la app:

   ```powershell
   flutter run
   ```

También se puede abrir en VS Code con la extensión Flutter/Dart.

## Conectar con Laravel

La URL inicial es `http://10.0.2.2:8000/api/v1`, la dirección con la que el emulador Android accede al puerto 8000 de Windows. Desde la raíz de tu proyecto backend inicia el servidor, habilitado para recibir conexiones desde la red local:

```powershell
php artisan migrate
php artisan db:seed --class=DemoMobileSeeder
php artisan serve --host=0.0.0.0 --port=8000
```

El seeder `DemoMobileSeeder` es exclusivo del entorno `local`. Crea registros de prueba para un conductor, dos auxiliares, un vehículo, una zona y servicios de hoy y mañana; al ejecutarlo muestra el correo y genera una nueva contraseña de prueba. Puedes repetirlo para restablecer **solo los servicios, asistencias y recorridos de la cuenta demo**; no borra los demás registros de la municipalidad.

En la pantalla de acceso, el icono de ajustes permite guardar otra **URL base completa**, incluido `/api/v1`. Para un teléfono físico conectado a la misma red Wi-Fi, reemplaza `10.0.2.2` por la dirección IPv4 local de la computadora, por ejemplo `http://192.168.1.20:8000/api/v1`. Si usas Apache/Laragon en lugar de `artisan serve`, configura la URL correspondiente a la carpeta `public` del backend.

Para una compilación:

```powershell
flutter build apk --release --dart-define=MUNI_API_BASE_URL=https://tu-dominio.gob.pe/api/v1
```

El APK se genera en `build/app/outputs/flutter-apk/app-release.apk`. La dirección de desarrollo HTTP se permite únicamente en el manifiesto **debug**; las compilaciones **release** exigen HTTPS. No distribuyas un APK de producción con una URL HTTP.

## Flujos incluidos

- Inicio/cierre de sesión de conductor mediante token Bearer.
- Jornada y agenda de programaciones asignadas al conductor autenticado.
- Registro de asistencia del conductor y de toda la cuadrilla asignada.
- Inicio y finalización del servicio con validación de presencia y posición GPS.
- Mapa de la zona municipal, trazo del recorrido, posición del vehículo e historial.
- Configuración del servidor y persistencia de sesión/URL en el dispositivo.
- Acceso ciudadano y registro con selección de zona por ubicación o manualmente.
- Programaciones de la zona, detalle en mapa y seguimiento de recorridos con actualización periódica.
- Historial ciudadano y calificación de los servicios finalizados.

La pantalla inicial conserva el ingreso de conductores y ofrece el acceso ciudadano. Los mapas usan teselas de OpenStreetMap y muestran su atribución. Se requiere conexión a internet para descargar el mapa y conectarse con la API. En el recorrido del conductor, mantén abierta la pantalla del mapa: en esta versión la posición se envía al servidor cada 30 segundos mientras la pantalla está activa; el seguimiento no se ejecuta en segundo plano. El cliente ciudadano consulta el recorrido activo cada 15 segundos.

## Comprobaciones

```powershell
flutter analyze
flutter test
flutter build apk --debug
```

## Generar los manuales Word

En Windows, instala las dependencias opcionales del generador y ejecuta el script desde la raíz del repositorio:

```powershell
python -m pip install python-docx Pillow
python generate_visual_manuals.py
```

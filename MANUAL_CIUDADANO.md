# Manual de usuario: MuniRuta para ciudadanos

**Versión:** 1.0  
**Perfil:** Ciudadano  
**Aplicación:** MuniRuta / RSU Ciudadano

## 1. Propósito y alcance

Este manual explica cómo crear y usar una cuenta ciudadana para consultar las programaciones municipales de recolección, revisar los recorridos y calificar los servicios finalizados.

El documento de referencia describe también módulos administrativos —por ejemplo, vehículos, personal, vacaciones y programación municipal—. Esos módulos no forman parte del espacio ciudadano de esta aplicación. Las opciones que ve cada persona dependen de su perfil.

### Qué puedes hacer desde tu cuenta

- Crear una cuenta personal y asociarla a una zona de servicio.
- Consultar las fechas y turnos publicados para esa zona.
- Revisar los datos del vehículo y la cuadrilla asociados a una programación.
- Ver un recorrido activo y los puntos GPS que el equipo de trabajo haya enviado.
- Consultar servicios finalizados, enviar una valoración y cambiar la zona de servicio.

La aplicación es de consulta y participación ciudadana. No permite crear, reprogramar ni cancelar los turnos municipales.

## Guía rápida de uso

| Si necesitas... | Ve a... |
|---|---|
| Crear una cuenta | Pantalla inicial → **Crear cuenta ciudadana** |
| Consultar una fecha de recolección | **Inicio** → selector de mes → programación |
| Ver el mapa y la cuadrilla | **Inicio** → programación |
| Seguir un servicio que ya empezó | **Inicio** → **Ver recorrido en tiempo real** |
| Revisar un servicio finalizado o calificarlo | **Historial** → recorrido |
| Cambiar la zona asociada a tu cuenta | **Perfil** → **Cambiar mi zona** |

## 2. Antes de empezar

Necesitas:

- Una conexión a Internet.
- La dirección web o aplicación móvil habilitada por la municipalidad.
- Una cuenta ciudadana registrada. Para crearla, ten a mano tu DNI y una dirección de correo electrónico.
- Permitir la ubicación solo si quieres que la aplicación detecte tu zona automáticamente o mostrar tu posición junto a un recorrido activo. También puedes escoger la zona manualmente.

Los mapas descargan información de OpenStreetMap; por ello necesitan conexión. La municipalidad debe mantener disponible la API para iniciar sesión y cargar los datos.

### Uso desde navegador o teléfono

- Abre la dirección oficial comunicada por la municipalidad. Una dirección local como `127.0.0.1` solo suele estar disponible en el mismo equipo donde se ejecuta el servidor; no es una dirección pública para otros teléfonos.
- En web, mantén JavaScript habilitado y permite las ventanas o permisos que el sitio requiera.
- Para detectar una zona mediante el GPS, el navegador debe permitir la ubicación. En web, la geolocalización requiere normalmente HTTPS o `localhost`.
- La consulta de programaciones no requiere activar la ubicación si ya tienes una zona asignada.

## 3. Crear una cuenta

1. Abre MuniRuta.
2. En la pantalla inicial, selecciona **Crear cuenta ciudadana**.
3. Completa los datos solicitados:
   - DNI de 8 dígitos.
   - Nombres y apellidos.
   - Correo electrónico.
   - Contraseña de al menos 8 caracteres.
4. Selecciona **Seleccionar zona**.
5. Escoge una de estas opciones:
   - **Encontrar mi ubicación:** concede permiso de ubicación cuando el dispositivo o navegador lo solicite. La aplicación consulta qué zona municipal corresponde a esa posición.
   - **Zona municipal:** selecciona una zona disponible de la lista.
6. Revisa la zona y su ubicación en el mapa y pulsa **Seleccionar esta zona**.
7. Vuelve al formulario y pulsa **Registrarme**.

La selección de zona es obligatoria para completar el registro. Si no deseas compartir tu ubicación, selecciona la zona en la lista. Si no aparece la zona que necesitas, consulta con la municipalidad.

### Cómo elegir la zona correctamente

1. Comprueba que el nombre de la zona corresponda al lugar donde recibes el servicio, no al lugar donde te encuentras temporalmente.
2. Usa **Encontrar mi ubicación** solo si el GPS del dispositivo está activo y estás físicamente en la zona que deseas asociar.
3. Si la detección no es precisa, selecciona la zona desde la lista y revisa su descripción y perímetro en el mapa.
4. Pulsa **Seleccionar esta zona** para devolver la selección al formulario; después debes completar el registro con **Registrarme**.

La ubicación actual ayuda a encontrar una zona, pero no sustituye la comprobación del nombre y del área del servicio.

## 4. Iniciar sesión

1. En la pantalla inicial, escribe el correo y la contraseña usados al registrarte.
2. Pulsa **Ingresar a MuniRuta**.
3. La aplicación reconoce el tipo de cuenta y abre el espacio correspondiente.

Si todavía no tienes cuenta, usa **Crear cuenta ciudadana**. No compartas tu contraseña con otras personas. Si no recuerdas la contraseña, contacta al área municipal encargada de las cuentas: la pantalla actual no ofrece una opción de recuperación.

### Errores habituales al acceder

- Revisa que no haya espacios al inicio o al final del correo.
- Comprueba el idioma del teclado y las mayúsculas de la contraseña.
- Si la cuenta se creó recientemente y el acceso sigue fallando, verifica que el registro se haya completado y consulta al soporte municipal.
- No crees varias cuentas para intentar resolver un problema de inicio de sesión; el personal municipal puede revisar el estado de la cuenta existente.

## 5. Inicio: consultar programaciones

La pestaña **Inicio** muestra tu nombre, la zona seleccionada y las programaciones disponibles para esa zona.

1. Revisa la fecha, el estado, el turno y el horario de cada programación.
2. Para consultar otro mes, pulsa el selector del mes junto a **Mis programaciones** y elige una fecha de la lista.
3. Para volver a consultar los datos del servidor, desliza la lista hacia abajo.
4. Si no hay programaciones, se mostrará un aviso; esto no significa necesariamente que exista un error.

La disponibilidad y el contenido de las programaciones dependen de los datos publicados por la municipalidad.

### Cómo leer una tarjeta de programación

- **Fecha:** día previsto para el servicio.
- **Estado:** estado publicado por el sistema municipal; si no coincide con la información recibida por otros medios, confirma con la municipalidad.
- **Turno y horario:** franja horaria asignada. El horario publicado es una referencia del turno, no una promesa de llegada a una hora exacta.
- **Flecha o tarjeta seleccionable:** abre el detalle disponible para esa programación.

El calendario puede no mostrar información si la zona no tiene turnos publicados para el mes seleccionado. Comprueba primero la zona y el mes, y luego actualiza la pantalla.

## 6. Ver el detalle de una programación

1. Pulsa una programación en **Inicio**.
2. Revisa la fecha y el estado, la zona, el vehículo, el conductor, los ayudantes y el turno con su horario.
3. Consulta el mapa de la zona.
4. Si la programación ya tiene un recorrido asociado, pulsa **Ver recorrido en mapa** para abrir su detalle.

La pantalla ciudadana permite consultar la programación; no permite cambiar el turno, el vehículo ni la cuadrilla.

### Qué revisar en el detalle

Antes de consultar el mapa, verifica que la fecha y la zona sean las que esperas. El detalle puede incluir:

- Estado, turno y horas de inicio y término del turno.
- Nombre y código del vehículo.
- Conductor y ayudantes asignados.
- Mapa del perímetro de la zona.
- Acceso a un recorrido si el sistema ya lo relacionó con esa programación.

La información puede actualizarse después de una reprogramación municipal. Si ves datos que parecen antiguos, vuelve a **Inicio**, actualiza la lista y abre otra vez el detalle.

## 7. Seguir un recorrido activo

Cuando haya un servicio en curso en tu zona, aparecerá en **Inicio**. Pulsa **Ver recorrido en tiempo real** para abrir el seguimiento.

- El mapa consulta el estado y los puntos del recorrido automáticamente cada 15 segundos mientras la pantalla está abierta.
- El mapa puede mostrar el camión, el trazo registrado, tu zona y la hora del último punto recibido.
- Si autorizas la ubicación, también puede mostrar tu posición en el mapa; esa posición se vuelve a consultar aproximadamente cada 30 segundos.
- La ubicación del ciudadano se utiliza para mostrar el marcador en su dispositivo y **no se envía al servidor como un punto del recorrido del camión**.
- La posición del camión depende de los puntos GPS que el trabajador haya podido enviar. Si no aparecen puntos recientes, espera un momento o usa el botón de actualizar.

La ubicación del dispositivo es opcional para consultar el recorrido. Si deniegas el permiso o el GPS no está disponible, aún puedes ver los datos del recorrido, aunque no aparecerá tu marcador.

### Cómo interpretar el mapa

- **Camión recolector:** última posición del vehículo reportada por la aplicación del trabajador.
- **Recorrido:** trazo formado a partir de los puntos GPS recibidos; puede ser incompleto si el equipo dejó de transmitir.
- **Tu ubicación:** posición consultada en tu propio dispositivo, si autorizaste el permiso.
- **Actualizado:** hora del último punto del camión que recibió el servidor.

El mapa no calcula una hora estimada de llegada ni confirma que el camión esté detenido en una dirección. La frecuencia de consulta de 15 segundos es del lado ciudadano; la frecuencia de envío del GPS del camión depende de la pantalla de trabajo y de su conectividad.

### Si no aparece el camión o el trazo

1. Pulsa el icono para actualizar el detalle.
2. Comprueba si la hora de actualización cambia después de unos segundos.
3. Verifica tu conexión y vuelve a **Inicio** para confirmar que el recorrido siga activo.
4. Si el recorrido sigue sin actualizarse, informa a la municipalidad indicando la zona, la fecha y la hora aproximada del problema.

## 8. Historial y calificación

### Consultar el historial

1. Abre la pestaña **Historial**.
2. Selecciona un recorrido finalizado para consultar su mapa, fecha, turno, vehículo, personal asignado y puntos registrados.
3. Desliza la lista hacia abajo para actualizarla.

### Calificar un servicio

1. Abre el detalle de un recorrido finalizado que todavía no hayas calificado.
2. Pulsa **Calificar servicio**.
3. Selecciona de 1 a 5 estrellas.
4. Si lo deseas, escribe un comentario de hasta 1000 caracteres.
5. Pulsa **Enviar valoración**.

Después de enviar la valoración, el detalle muestra tu calificación y, cuando hay datos disponibles, el promedio del servicio. La pantalla no ofrece una opción para editar una valoración ya enviada.

### Recomendaciones para valorar

- Califica el servicio que aparece en el detalle seleccionado.
- El comentario es opcional; describe hechos relacionados con la recolección y evita incluir contraseñas, DNI u otra información privada.
- Si el servicio no aparece todavía en **Historial**, actualiza la pantalla. Los recorridos en curso no se muestran como servicios finalizados para calificar.
- Una valoración enviada no se puede modificar desde la interfaz actual. Si la enviaste por error, comunícate con la municipalidad.

## 9. Perfil, zona y cierre de sesión

1. Abre **Perfil** en la barra inferior.
2. Revisa los datos de tu cuenta y la zona de servicio.
3. Para cambiar de zona, pulsa **Cambiar mi zona**, elige una zona disponible y confirma. Las programaciones que verás dependerán de la zona guardada.
4. Para salir de tu cuenta, pulsa **Cerrar sesión**.

### Al cambiar de zona

El cambio afecta las programaciones y recorridos que se muestran en **Inicio**. Selecciona la zona donde recibes normalmente el servicio. Si la zona anterior sigue apareciendo, vuelve a la pantalla de inicio y actualiza la información.

## 10. Solución de problemas

| Situación | Qué hacer |
|---|---|
| No puedo iniciar sesión | Comprueba el correo y la contraseña. Si persiste, pide a la municipalidad que revise el estado de la cuenta. |
| No puedo registrarme | Verifica que el DNI tenga 8 dígitos, que el correo sea válido, que la contraseña tenga al menos 8 caracteres y que hayas elegido una zona. |
| No se detecta mi zona | Activa la ubicación y concede permiso, o escoge manualmente una zona de la lista. La detección requiere conexión con la API. |
| No veo programaciones | Confirma la zona y el mes seleccionados, actualiza la pantalla y consulta si la municipalidad ya publicó el calendario. |
| El mapa aparece vacío o no carga | Comprueba la conexión a Internet. Los mapas necesitan acceder al servicio de teselas de OpenStreetMap. |
| No aparece mi ubicación | Activa el servicio de ubicación y el permiso para el navegador o dispositivo. En web, abre la aplicación mediante HTTPS o localhost y revisa los permisos del sitio. |
| El recorrido no se actualiza | Pulsa actualizar, espera el siguiente ciclo de consulta y comprueba la conexión. La posición del camión depende del GPS del equipo de trabajo y de que el servicio siga activo. |
| No puedo cambiar de zona | Comprueba que escogiste una zona disponible y que la API responde. Si el cambio se rechaza, conserva la zona actual y contacta a la municipalidad. |
| Veo una pantalla de carga permanente | Actualiza la página una vez. Si continúa, vuelve a iniciar sesión y avisa al soporte si el problema se repite. |
| La aplicación dice que no hay conexión | Comprueba Wi-Fi o datos móviles y vuelve a cargar. Si otras páginas funcionan, el servidor municipal puede estar temporalmente fuera de servicio. |
| La valoración no aparece | Vuelve al detalle y actualiza. No envíes la valoración repetidas veces; si no se refleja, consulta al soporte municipal. |

### Qué información enviar al soporte

Indica el perfil **Ciudadano**, la pantalla donde ocurre el problema, la zona, la fecha y el mensaje de error exacto. Añade el navegador o dispositivo utilizado y la hora aproximada. No envíes tu contraseña, códigos de sesión ni capturas donde se vean datos personales que no sean necesarios.

## 11. Preguntas frecuentes

**¿Necesito permitir mi ubicación para consultar las fechas?**  
No. Puedes seleccionar la zona manualmente. El permiso de ubicación se usa para la detección automática y para mostrar tu propio marcador al consultar un recorrido activo.

**¿Por qué las fechas no coinciden con otro aviso municipal?**  
La aplicación presenta los datos publicados por el sistema. Actualiza la lista y confirma con la municipalidad cuál es el aviso vigente.

**¿Puedo elegir una zona distinta cada vez que consulto el calendario?**  
La zona se guarda en tu perfil. Para ver otra zona, cámbiala desde **Perfil** y luego actualiza **Inicio**.

**¿La posición del camión se actualiza cada 15 segundos?**  
La aplicación ciudadana consulta el recorrido cada 15 segundos. El camión solo se moverá en el mapa cuando el dispositivo del trabajador envíe nuevos puntos GPS.

**¿Puedo calificar un recorrido que sigue en curso?**  
No desde la pantalla actual. La calificación está disponible en el detalle de un recorrido finalizado que aún no hayas valorado.

## 12. Uso responsable y privacidad

- Protege tus credenciales y cierra la sesión si compartes el dispositivo.
- Concede ubicación únicamente si quieres usar las funciones que la necesitan.
- Al usar **Encontrar mi ubicación**, las coordenadas se envían a la API municipal para identificar la zona correspondiente.
- Envía comentarios respetuosos y relacionados con el servicio.
- La ubicación que se muestra como **Tu ubicación** no forma parte del registro GPS del camión.

## 13. Glosario

| Término | Significado |
|---|---|
| Zona de servicio | Área municipal asociada a tu cuenta y utilizada para mostrar programaciones. |
| Programación | Servicio planificado para una fecha, turno, zona y cuadrilla. |
| Recorrido activo | Servicio iniciado por el equipo de trabajo y cuyos puntos GPS pueden consultarse. |
| Punto GPS | Posición que un dispositivo registra y transmite para representar el movimiento del camión. |
| API municipal | Servicio que valida la cuenta y entrega programaciones, zonas y recorridos a la aplicación. |


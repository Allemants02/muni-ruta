# Manual de usuario: MuniRuta para trabajadores

**Versión:** 1.0  
**Perfil documentado:** Trabajador operativo con cuenta de conductor  
**Aplicación:** MuniRuta

## 1. Propósito y alcance

Este manual describe el uso de MuniRuta para consultar servicios asignados, registrar la asistencia de la cuadrilla, iniciar y seguir un recorrido, finalizarlo y revisar el historial.

En la aplicación móvil/web revisada, el espacio operativo corresponde a una cuenta de conductor. Los ayudantes aparecen como integrantes de la cuadrilla en la programación, pero no tienen un flujo de inicio de sesión independiente documentado en esta aplicación. La administración de vehículos, contratos, vacaciones, zonas y generación de programaciones corresponde a otros módulos y no se realiza desde este espacio.

## 2. Requisitos

- Una cuenta de trabajador habilitada por la municipalidad y asociada a programaciones.
- Correo y contraseña de esa cuenta.
- Conexión a Internet y acceso al servidor municipal (API).
- Ubicación/GPS activado y permiso concedido para registrar el inicio, los puntos y el fin del recorrido.
- Para seguir transmitiendo posiciones, mantener abierta la pantalla del recorrido durante el servicio.

En un navegador, la geolocalización normalmente requiere un contexto seguro: HTTPS o localhost. Si se usa un teléfono, permite la ubicación para la aplicación o el navegador.

### Preparar el equipo antes del turno

1. Carga el teléfono o equipo y comprueba que la conexión a Internet funcione.
2. Activa los servicios de ubicación y permite el acceso para MuniRuta.
3. Abre la dirección oficial de la aplicación y comprueba que el servidor responda.
4. Confirma la fecha y la zona horaria del dispositivo; la agenda de hoy se determina con la fecha que usa el sistema.
5. Si el servicio requiere que el GPS se transmita durante la jornada, mantén la pantalla del recorrido abierta y lleva el equipo contigo en condiciones seguras.

No uses el dispositivo mientras conduces. La consulta y operación de la aplicación debe realizarse con el vehículo detenido y conforme a las indicaciones del supervisor.

## 3. Iniciar sesión

1. Abre la dirección de MuniRuta proporcionada por la municipalidad.
2. En la pantalla inicial, introduce el correo y la contraseña de tu cuenta.
3. Pulsa **Ingresar a MuniRuta**.
4. La aplicación abrirá el espacio correspondiente a la cuenta. El perfil operativo de esta guía muestra las pestañas **Mi día**, **Agenda**, **Recorrido** e **Historial**.

El botón **Crear cuenta ciudadana** es para residentes; no crea una cuenta de trabajador. Si tus credenciales no funcionan o tu cuenta no tiene servicios asignados, contacta al administrador municipal.

### Diferencia entre trabajador y ayudante

La guía describe el flujo operativo de la cuenta de conductor. El conductor registra la asistencia de la cuadrilla y opera el recorrido desde esta cuenta. Los ayudantes aparecen como personal asignado, pero la interfaz móvil/web revisada no ofrece para ellos un panel de inicio de sesión y seguimiento separado.

### Dirección del servidor

Si la municipalidad indica que debes cambiar el servidor, usa el icono de ajustes en la pantalla de acceso, escribe la URL base completa de la API y conserva la ruta `/api/v1`. En el emulador Android del proyecto, la configuración de desarrollo utiliza `http://10.0.2.2:8000/api/v1`; en un teléfono físico o en producción debe usarse la dirección indicada por la municipalidad. No sustituyas la dirección por una URL de ejemplo sin confirmarlo con soporte.

No compartas una dirección de desarrollo como si fuera el servidor de producción. Si el servidor se cambia desde los ajustes, verifica la dirección con soporte antes de volver a iniciar sesión.

## 4. Mi día

La pestaña **Mi día** resume la jornada y las programaciones asignadas para la fecha actual.

1. Comprueba tu nombre, la fecha y la cantidad de servicios.
2. Revisa la tarjeta de estado para saber si hay un recorrido en curso.
3. Pulsa una programación para ver el detalle.
4. Desliza la pantalla hacia abajo para actualizar los datos.

Si no aparecen servicios, revisa **Agenda** y confirma con la municipalidad que la asignación y la fecha sean correctas.

### Verificación rápida al abrir la jornada

- Confirma que el nombre de la cuenta corresponda al trabajador que realizará la operación.
- Comprueba que el resumen de la fecha sea el esperado.
- Si aparece un recorrido activo, entra a **Recorrido** y continúa ese servicio; no inicies otro recorrido para la misma operación.
- Si la tarjeta muestra que no hay servicios, no reutilices una programación de otra fecha: consulta la agenda o al supervisor.

## 5. Agenda y detalle del servicio

1. Abre **Agenda** para consultar los servicios de hoy y los próximos servicios.
2. Si la lista ofrece **Cargar más programaciones**, púlsalo para consultar la siguiente página.
3. Selecciona el servicio que vas a realizar.
4. En **Detalle de servicio**, confirma la fecha, zona, turno, vehículo, observaciones y miembros de la cuadrilla.
5. Antes de registrar asistencia, verifica físicamente quiénes están presentes.

La asistencia solo se puede registrar para la fecha actual y antes de que exista un recorrido asociado.

### Comprobaciones antes de registrar

Confirma con la orden de trabajo o con el supervisor:

- Que la fecha y el turno correspondan al servicio que vas a realizar.
- Que la zona sea la que atenderá la cuadrilla.
- Que el vehículo y el código de unidad sean los correctos.
- Que el conductor y cada ayudante asignado estén presentes.
- Que las observaciones del servicio no indiquen una modificación reciente.

Si la pantalla contiene una asignación incorrecta, no intentes corregirla desde un control que no esté disponible. Solicita al administrador municipal que revise la programación.

## 6. Registrar la asistencia de la cuadrilla

1. En el detalle del servicio, identifica cada integrante de la cuadrilla.
2. Marca **Presente** para cada integrante que esté efectivamente presente.
3. Revisa que nadie quede sin marcar.
4. Pulsa **Guardar asistencia** cuando todas las personas asignadas estén presentes.
5. Espera la confirmación de que la asistencia fue registrada.

### Regla importante de la aplicación

La versión actual permite guardar la asistencia **únicamente cuando todos los integrantes asignados están presentes**. Si alguien está ausente, el botón de guardado no permite registrar una asistencia parcial o con ausencias. No marques a una persona como presente si no lo está. Informa la situación al supervisor o administrador municipal para que revise la cuadrilla o la programación.

El recorrido solo puede iniciarse cuando la asistencia esté completa, todas las personas estén marcadas presentes, el servicio sea de hoy, continúe en estado **Programado** y todavía no tenga un recorrido iniciado.

### Qué hacer si una persona está ausente

1. No la marques como presente.
2. No intentes guardar una asistencia parcial: la aplicación no la admite en esta operación.
3. Informa al supervisor o administrador municipal el nombre de la programación y la persona ausente.
4. Espera a que se confirme una corrección autorizada de la cuadrilla o de la programación.
5. Actualiza el detalle antes de continuar y vuelve a comprobar la lista.

Esta regla evita registrar una asistencia que no coincide con la situación real. La interfaz del conductor no sustituye el proceso municipal de reemplazo de personal.

## 7. Iniciar un recorrido

1. Con la asistencia confirmada, pulsa **Iniciar recorrido** en el detalle del servicio.
2. Autoriza el acceso a la ubicación y comprueba que el servicio de ubicación del dispositivo esté activo.
3. Espera a que la aplicación envíe la ubicación inicial y abra la pantalla **Recorrido en curso**.
4. Confirma que el estado y la zona correspondan al servicio que estás realizando.

Si no se puede obtener o enviar la ubicación inicial, el recorrido no se iniciará. Revisa permisos, GPS y conectividad e inténtalo nuevamente. Si persiste, informa al supervisor.

### Si no aparece el botón para iniciar

Comprueba todas estas condiciones en el detalle actualizado:

1. La programación corresponde a hoy.
2. El estado continúa como **Programado**.
3. La asistencia de toda la cuadrilla está completa.
4. Cada integrante está marcado presente.
5. No existe ya un recorrido asociado.
6. El equipo tiene ubicación habilitada y puede consultar la API.

Si una condición no se cumple, la aplicación puede ocultar la opción. No modifiques la fecha del equipo ni intentes iniciar un servicio diferente para eludir la validación; comunica el caso al administrador.

## 8. Seguir el recorrido y registrar posiciones

En **Recorrido en curso** puedes consultar el mapa, el estado del servicio, la cantidad de puntos GPS y la hora del último envío.

- La aplicación intenta obtener y enviar una posición aproximadamente cada 30 segundos mientras la pantalla de seguimiento permanece abierta.
- Usa el botón de ubicación/actualización para solicitar un registro manual.
- Mantén activa la ubicación del dispositivo, conexión a Internet y abierta la pantalla durante el trayecto.
- Revisa los avisos que aparecen si falla el permiso de ubicación o la comunicación con el servidor.

El registro GPS no continúa en segundo plano si sales de esta pantalla o cierras la aplicación. Si necesitas atender otra tarea, vuelve al recorrido cuanto antes y comprueba el estado antes de finalizar.

### Cómo confirmar que el seguimiento está funcionando

- Comprueba que el contador de puntos GPS aumente después de un envío correcto.
- Revisa la hora de **Último envío** cuando aparezca.
- Observa el mapa para confirmar que los nuevos puntos se agreguen al trazo.
- Si se muestra un error de ubicación, revisa primero el permiso y el servicio GPS; si el error menciona conexión, comprueba los datos móviles o Wi-Fi.
- Usa el botón de ubicación para solicitar un registro manual cuando el vehículo esté detenido en un lugar seguro.

Un marcador que no se mueve no demuestra por sí solo un fallo del vehículo o del mapa: puede ser que el GPS no tenga señal o que el teléfono no haya podido transmitir el punto.

## 9. Finalizar el recorrido

1. Al terminar efectivamente el servicio, vuelve a **Recorrido en curso**.
2. Pulsa **Finalizar recorrido**.
3. Mantén activa la ubicación y espera a que se envíe la posición final.
4. Comprueba el mensaje de confirmación y que el estado aparezca como finalizado.

No finalices un recorrido que todavía está en curso. La acción registra el cierre del servicio; si la ubicación o el servidor fallan, corrige el problema y vuelve a intentarlo. Si no se completa, informa al supervisor para evitar que el recorrido quede abierto.

### Comprobaciones de cierre

Antes de cerrar, confirma que la recolección haya concluido en la zona asignada. Después de pulsar **Finalizar recorrido**:

- Espera el mensaje de confirmación, no cierres la aplicación de inmediato.
- Confirma que el estado cambie a finalizado y que se registre la hora de fin.
- Si aparece un error, revisa si el recorrido continúa activo antes de volver a pulsar el botón.
- Si no puedes finalizarlo, informa al supervisor con la fecha, la zona y el mensaje que muestra la aplicación.

## 10. Consultar recorrido e historial

- En **Recorrido**, puedes ver el mapa de la zona, el servicio activo o el servicio más reciente y continuar el seguimiento si corresponde.
- En **Historial**, selecciona un recorrido para revisar su fecha, zona, horas, vehículo y puntos GPS.
- Desliza la lista hacia abajo para actualizarla.

Los datos visibles corresponden a los recorridos de la cuenta autenticada y a las asignaciones devueltas por el servidor.

El historial sirve para consultar registros anteriores; no permite editar la asistencia ni volver a abrir un servicio finalizado.

## 11. Perfil y cierre de sesión

1. Pulsa el icono de perfil en la parte superior para revisar los datos de la cuenta.
2. Desde el perfil puedes configurar el servidor municipal si soporte te lo solicita.
3. Selecciona **Cerrar sesión** cuando termines, especialmente si el dispositivo es compartido.

## 12. Solución de problemas

| Situación | Qué hacer |
|---|---|
| Credenciales rechazadas | Comprueba correo y contraseña. Solicita al administrador que confirme que la cuenta de trabajador está habilitada. |
| Agenda vacía o servicio no disponible | Actualiza la pantalla, revisa la fecha y consulta al administrador sobre tu asignación. |
| No se puede guardar asistencia | Confirma que cada integrante esté marcado y que todos estén presentes. Si existe una ausencia, no alteres el dato; avisa al supervisor. |
| No aparece la opción para iniciar | Verifica que el servicio sea de hoy, esté **Programado**, no tenga otro recorrido iniciado y que la asistencia completa indique que todos están presentes. |
| No se obtiene GPS | Activa ubicación, concede permiso al navegador/dispositivo y verifica HTTPS o localhost cuando trabajes en web. |
| No se registran puntos durante el recorrido | Mantén abierta la pantalla **Recorrido en curso**, revisa Internet y pulsa actualizar. El envío automático ocurre aproximadamente cada 30 segundos. |
| El mapa no carga | Comprueba Internet y el acceso al servicio de mapas de OpenStreetMap. |
| Error de conexión con la API | Confirma que el servidor esté operativo y que la URL base sea la indicada por soporte, incluido `/api/v1`. |
| Asistencia guardada pero no aparece confirmada | Actualiza el detalle y vuelve a consultar los estados. Si no coincide con la respuesta del sistema, informa al administrador antes de iniciar. |
| El recorrido ya aparece activo | Entra a **Recorrido** para continuarlo. No crees una segunda operación para el mismo servicio. |
| El botón de finalizar no completa la operación | No cierres la pantalla enseguida. Comprueba GPS y red, actualiza el detalle y verifica si el servicio sigue en curso antes de volver a intentar. |
| La zona o el vehículo no coinciden | No inicies el servicio con una asignación dudosa. Contacta al supervisor o administrador para que corrija la programación. |
| La pantalla parece congelada | Espera unos segundos, comprueba la conexión y actualiza una vez. Si el problema continúa, anota el mensaje y avisa al soporte. |

### Reporte útil para el supervisor o soporte

Al informar un incidente, incluye la fecha y el turno, zona, código de programación o vehículo si aparece, etapa en que ocurrió, hora aproximada y texto exacto del error. No envíes contraseñas, tokens ni capturas con datos de personas que no sean necesarios para resolverlo.

## 13. Buenas prácticas

- Verifica la cuadrilla y el servicio antes de empezar.
- Registra únicamente la asistencia real; no confirmes a una persona ausente como presente.
- Concede ubicación durante el uso de las funciones operativas y mantén el GPS habilitado durante el recorrido.
- Mantén abierta la pantalla de seguimiento y observa los mensajes de error.
- Finaliza el servicio solo después de completar la recolección.
- No compartas credenciales ni dejes la sesión abierta en un equipo compartido.

## 14. Casos habituales

### Todos están presentes y la asistencia se puede guardar

Confirma la fecha y la programación, marca presente a cada integrante, guarda la asistencia y espera la confirmación. Cuando todos los estados estén confirmados y el servicio siga programado para hoy, inicia el recorrido y mantén abierta su pantalla.

### Falta un integrante

Detén el flujo antes de guardar. No registres a una persona ausente como presente. Informa al supervisor y espera una actualización autorizada de la asignación; después vuelve a cargar el detalle.

### Se pierde la conexión durante el recorrido

Mantén la pantalla abierta si es seguro, restablece la conexión y consulta el estado del recorrido. La aplicación puede no enviar puntos mientras no alcance el servidor. No des por finalizado el servicio hasta recibir confirmación.

### El servicio ya figura como finalizado

No intentes iniciar otro recorrido para esa programación. Consulta el historial y comunica al administrador cualquier inconsistencia entre el registro y la operación real.

## 15. Funciones fuera del alcance de esta cuenta

La aplicación operativa revisada no ofrece al conductor acciones de administración para crear zonas, editar vehículos, asignar contratos, aprobar vacaciones, modificar programaciones ni gestionar usuarios. Esas tareas pertenecen al sistema administrativo y deben realizarlas los perfiles autorizados.

La cuenta del conductor tampoco reemplaza el control formal de asistencia del área de personal. En este flujo, la asistencia registrada se limita a la cuadrilla del servicio y está sujeta a la regla de que todos estén presentes.

## 16. Glosario

| Término | Significado |
|---|---|
| Programación | Servicio municipal asignado a una fecha, zona, turno, vehículo y cuadrilla. |
| Cuadrilla | Conductor y ayudantes asociados al servicio que se muestra en el detalle. |
| Asistencia completa | Estado registrado para cada persona asignada; el inicio requiere que todos figuren presentes. |
| Recorrido activo | Servicio que ya fue iniciado y todavía no fue finalizado. |
| Punto GPS | Posición del dispositivo que se registra y envía al servidor para dibujar el recorrido. |
| API municipal | Servicio que autentica la cuenta y comunica la app con la información del sistema. |


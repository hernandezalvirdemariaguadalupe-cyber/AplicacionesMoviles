# Matriz de pruebas: Práctica 5

Las mismas pruebas funcionales se ejecutan en ambas plataformas. Llena la columna **Resultado obtenido** y enlaza la captura correspondiente.

## Dispositivos

| Plataforma | Dispositivo / simulador | Sistema operativo | Cómo se ejecutó |
|---|---|---|---|
| Android | Emulador `Medium_Phone_API_37.0` | Android (API 37) | `flutter drive` local + pruebas manuales |
| Android | Emulador `Android SDK built for x86_64`, CI | Android 7.0 (API 24) | GitHub Actions, job `android-e2e` (run [45114468602](https://github.com/hernandezalvirdemariaguadalupe-cyber/AplicacionesMoviles/actions/runs/45114468602)) |
| iOS | **Simulador** iPhone 17 Pro, CI | iOS 26.5 | GitHub Actions, job `ios-e2e` (`macos-latest`, run [45114468602](https://github.com/hernandezalvirdemariaguadalupe-cyber/AplicacionesMoviles/actions/runs/45114468602)) |

> Las capturas con datos de la cuenta de Google tienen el nombre y el usuario tapados para no publicar información personal.

> Las pruebas de iOS se hicieron en **simulador** (permitido por la práctica), por no contar con una Mac.

## Escenarios

En la columna Auto, **E2E** quiere decir que lo cubre la prueba automatizada `integration_test/app_test.dart` (con captura) y **Manual** que se prueba a mano.

| # | Escenario | Pasos | Resultado esperado | Auto | Android: obtenido / captura | iOS: obtenido / captura |
|---|---|---|---|---|---|---|
| 1 | Consulta REST: registro, login y CRUD (P2) | Registrar usuario → entrar → *Tareas* → **+** crear → marcar completada (PUT) → borrar (DELETE) → deslizar para recargar (GET) | Se crea, actualiza y elimina. Se muestra "Cargado en N ms" | E2E (crear) + Manual | ✅ Login y POST de tarea (E2E) · [Android 7.0](evidencias/android_api24/03_tareas_crud.png) / [API 37](evidencias/android/03_tareas_crud.png); PUT/DELETE/GET pendientes de prueba manual | ✅ Login y POST de tarea (E2E) · [captura](evidencias/ios/03_tareas_crud.png); PUT/DELETE/GET pendientes de prueba manual |
| 2 | Búsqueda pública | *Buscar* → "tolkien hobbit" → abrir un resultado | Lista de Open Library con portada, autor y año. El detalle muestra descripción y temas | E2E | ✅ 246 resultados con portada, autor y año; detalle con temas · [Android 7.0](evidencias/android_api24/04_busqueda_open_library.png) / [API 37](evidencias/android/04_busqueda_open_library.png) | ✅ 246 resultados con portada, autor y año; detalle con temas · [captura](evidencias/ios/04_busqueda_open_library.png) |
| 3 | Estado vacío y errores | Buscar "zzqxwvkj…" · con el modo avión, buscar un término nuevo · backend apagado | "Sin resultados…" · "Sin conexión" con botón Reintentar · "Error del servidor (HTTP …)". La app nunca se cierra | E2E (vacío) + Manual | ✅ Mensaje "Sin resultados" sin cierre · [Android 7.0](evidencias/android_api24/05_estado_vacio.png) / [API 37](evidencias/android/05_estado_vacio.png); errores de red/HTTP pendientes de prueba manual | ✅ Mensaje "Sin resultados" sin cierre · [captura](evidencias/ios/05_estado_vacio.png); errores de red/HTTP pendientes de prueba manual |
| 4 | Google: acceso y cierre de sesión | *Continuar con Google* → elegir cuenta → *Perfil* → *Cerrar sesión* | Entra con "Acceso: Google". Al cerrar vuelve al login | Manual | ✅ Emulador `Medium_Phone_API_37.0` (Android 17) contra Render: entra con "Acceso: Google" · al cerrar sesión vuelve al login · [perfil](evidencias/android_google/01_sesion_google_perfil.png) / [sesión cerrada](evidencias/android_google/03_sesion_cerrada.png) | Pendiente: requiere probarlo a mano en un simulador de iOS (no se automatiza en CI) |
| 5 | Favoritos | Detalle → ♥ → *Favoritos* → quitar ♥ | Aparece y desaparece. Persiste tras reiniciar | E2E | ✅ Se marca y aparece en *Favoritos* · [Android 7.0](evidencias/android_api24/06_detalle_favorito.png) / [API 37](evidencias/android/06_detalle_favorito.png); persistencia tras reinicio pendiente de prueba manual | ✅ Se marca y aparece en *Favoritos* · [captura](evidencias/ios/06_detalle_favorito.png); persistencia tras reinicio pendiente de prueba manual |
| 6 | Recomendaciones | Con favoritos → *Para ti* → *Generar* · con cuenta nueva → *Generar* | ≥3 libros con su explicación y puntos, más la tarjeta del criterio · sin datos: "Sugerencias iniciales" | E2E | ✅ ≥3 libros con puntos y tarjeta de criterio · [Android 7.0](evidencias/android_api24/09_recomendaciones.png) / [API 37](evidencias/android/09_recomendaciones.png) | ✅ ≥3 libros con puntos y tarjeta de criterio · [captura](evidencias/ios/09_recomendaciones.png) |
| 7 | Reinicio de la app | Cerrar la app por completo → abrir | La sesión se restaura sin pedir login. Favoritos, historial y recomendaciones siguen ahí | Manual | ✅ Parcial: tras forzar el cierre de la app, la sesión de Google se restaura sin pedir login ([captura](evidencias/android_google/02_reinicio_sesion_restaurada.png)); falta revisar favoritos/historial/recomendaciones tras reinicio | |
| 8 | Consulta offline | Activar el modo avión → reabrir la app → ver *Favoritos*, *Perfil > Historial*, *Tareas*, *Para ti* y repetir una búsqueda previa | Todo se muestra desde SQLite ("Copia local guardada el…"). La barra superior dice "Sin conexión" | E2E (parcial) + Manual | ✅ Sin red: favoritos desde SQLite, "N cambios en cola" · [Android 7.0](evidencias/android_api24/07_offline_favoritos_en_cola.png) / [API 37](evidencias/android/07_offline_favoritos_en_cola.png); modo avión real pendiente | ✅ Sin red: favoritos desde SQLite, "N cambios en cola" · [captura](evidencias/ios/07_offline_favoritos_en_cola.png); modo avión real pendiente |
| 9 | Reconexión y sincronización | Sin red: marcar 2 favoritos y quitar 1 → barra: "N cambios en cola" → activar la red | Se sincroniza solo. "Cambios pendientes: 0". La hora de la última sincronización se actualiza. En otro dispositivo o en el admin no hay duplicados | E2E + Manual | ✅ Al reconectar: enviadas 1 · aplicadas 1 · duplicadas 0 · [Android 7.0](evidencias/android_api24/08_reconexion_sincronizado.png) / [API 37](evidencias/android/08_reconexion_sincronizado.png) | ✅ Al reconectar: enviadas 1 · aplicadas 1 · duplicadas 0 · [captura](evidencias/ios/08_reconexion_sincronizado.png) |
| 10 | Admin autorizado | Entrar con la cuenta admin → *Perfil* → *Panel de administrador* → elegir un usuario | Se ven el historial y los favoritos de ese usuario | E2E (con credenciales) + Manual | ✅ Admin ve historial y favoritos del usuario · [Android 7.0](evidencias/android_api24/12_admin_historial_usuario.png) / [API 37](evidencias/android/12_admin_historial_usuario.png) | ✅ Admin ve historial y favoritos del usuario · [captura](evidencias/ios/12_admin_historial_usuario.png) |
| 11 | Acceso denegado | Con una cuenta normal → *Perfil* → *Probar acceso a /admin/users* | "Acceso denegado (HTTP 403)" | E2E | ✅ "Acceso denegado (HTTP 403)" · [Android 7.0](evidencias/android_api24/10_admin_denegado.png) / [API 37](evidencias/android/10_admin_denegado.png) | ✅ "Acceso denegado (HTTP 403)" · [captura](evidencias/ios/10_admin_denegado.png) |
| 12 | Aislamiento por cuenta | Cuenta A marca favoritos → cerrar sesión → entrar con la cuenta B | B no ve los favoritos ni el historial de A | Manual | | |

## Demostración de conectividad en tiempo real (para el video)

1. Abre la app con sesión iniciada y pon a la vista la barra superior (ícono de nube).
2. Activa el **modo avión**. La barra cambia a "Sin conexión · 0 cambios en cola".
3. Abre 2 libros y márcalos como favoritos. La barra muestra "2 cambios en cola" y en *Perfil* las búsquedas aparecen como "pendiente".
4. Desactiva el modo avión. La barra muestra "Sincronizando (reconexión)…" y luego "Sincronizado: enviadas N · aplicadas N…".
5. Con la cuenta admin, revisa que el usuario tenga exactamente esos favoritos, sin duplicados.

**Por qué no se pierden ni duplican datos:** las operaciones sólo salen de la cola cuando el servidor confirma su `op_id`, y el servidor ignora los `op_id` que ya procesó. Las pruebas `respuesta perdida + reintento` (app) y `test_sync_es_idempotente` (backend) lo verifican.

## Pruebas automatizadas

| Suite | Comando | Casos | Resultado |
|---|---|---|---|
| Backend (pytest) | `python -m pytest -v` | 10 | ✅ 10/10 (local, Python 3.12, Windows) |
| App unitarias | `flutter test` | 10 | ✅ 10/10 (local, Windows) |
| E2E Android | `flutter drive … -d emulator-5554` | 1 flujo / 10 escenarios (con admin) | ✅ aprobado en emulador `Medium_Phone_API_37.0` (Android 17), 12 capturas en [`evidencias/android`](evidencias/android) |
| E2E Android vs Render (HTTPS) | `flutter drive … --dart-define-from-file=config/render.json` | 1 flujo / 9 escenarios | ✅ aprobado contra `https://practica5-api.onrender.com`, 11 capturas en [`evidencias/android_render`](evidencias/android_render) |
| E2E Android 7.0 | GitHub Actions `android-e2e` | 1 flujo / 10 escenarios (con admin) | ✅ aprobado en emulador Android 7.0 (API 24) contra Render, 12 capturas en [`evidencias/android_api24`](evidencias/android_api24) |
| E2E iOS | GitHub Actions `ios-e2e` | 1 flujo / 10 escenarios (con admin) | ✅ aprobado en simulador iPhone 17 Pro (iOS 26.5) contra Render, 12 capturas y video en [`evidencias/ios`](evidencias/ios) |

## Defectos (issues)

| Issue | Descripción | Plataforma | Estado |
|---|---|---|---|
| [#1](https://github.com/hernandezalvirdemariaguadalupe-cyber/AplicacionesMoviles/issues/1) | Open Library falla por falta de la raíz TLS ISRG Root X1 | Android 7.0 | Cerrado, arreglado en `6d9e1b7` |
| [#2](https://github.com/hernandezalvirdemariaguadalupe-cyber/AplicacionesMoviles/issues/2) | La columna `query` de SearchHistory ocultaba `Model.query` | Backend | Cerrado, arreglado en `c45ab09` |
| [#3](https://github.com/hernandezalvirdemariaguadalupe-cyber/AplicacionesMoviles/issues/3) | Deploy en Render sin el driver `psycopg` | Backend (Render) | Cerrado, arreglado en `a3df5e8` |
| [#4](https://github.com/hernandezalvirdemariaguadalupe-cyber/AplicacionesMoviles/issues/4) | E2E: el snackbar tapaba *Cerrar sesión* | iOS (prueba) | Cerrado, arreglado en `6d9e1b7` |

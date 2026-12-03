# Informe técnico: Práctica 5

**Consulta de bases de datos vía APIs y funcionalidades específicas en aplicaciones multiplataforma (Android e iOS)**

María Guadalupe Hernández Alvirde · 2022630105 · 5CV4 · Desarrollo de aplicaciones móviles nativas · ESCOM-IPN

---

## 1. Introducción

En la Práctica 2 se construyó una API REST en Flask (dockerizada) con registro, login con JWT y un CRUD de tareas, consumida por una app Android nativa (Kotlin + Jetpack Compose + Retrofit). Ese cliente no funcionaba en iOS.

En esta práctica el cliente se **reconstruyó como una sola aplicación Flutter** que se ejecuta en Android e iOS con el mismo código. También se ampliaron backend y app con:

- consumo de una API pública (Open Library);
- historial de búsquedas y favoritos por usuario;
- recomendaciones;
- inicio de sesión con Google;
- rol administrador;
- funcionamiento sin conexión con sincronización controlada.

Se eligió **Flutter** sobre Kotlin Multiplatform por tres razones:

1. El entorno ya tenía Flutter configurado.
2. Toda la interfaz y la lógica quedan en un solo lenguaje (Dart).
3. Sin una Mac disponible, la compilación y prueba en iOS se automatiza más fácil en la nube (GitHub Actions con `macos-latest`).

## 2. Arquitectura

```
┌──────────────────────────── App Flutter (Dart, código común) ─────────────────────────────┐
│  UI (Material 3)  ─►  AppState (ChangeNotifier/Provider: sesión, red, sync, reintentos)    │
│                          │                                                                 │
│      ┌───────────────────┼───────────────────────┬───────────────────────┐                 │
│  AuthRepository     TaskRepository        LibraryRepository        BooksRepository         │
│  (login, Google)    (CRUD P2)             (favoritos, historial,   (Open Library +         │
│                                            cola, /me/sync)          caché)                 │
│      │                   │                       │                       │                 │
│  ApiClient (Dio, JWT, errores normalizados)       │              RecommendationService      │
│      │                                            │              + RecommendationEngine     │
│  SessionStore (flutter_secure_storage)      LocalDb (sqflite)                              │
└──────┼──────────────────────────────────────────────────────────────────────────────────────┘
       │ HTTPS                                                    │ HTTPS
       ▼                                                          ▼
 Backend Flask (Render, Docker, gunicorn)                 openlibrary.org / covers
  /register /login /tasks  (P2)                           accounts.google.com (OAuth)
  /auth/google /me /logout /me/* /admin/*  (P5)
  SQLAlchemy ► Postgres (Render) | SQLite (local)
```

**Componentes comunes (Dart, 100 % compartido):**
- UI;
- estado;
- repositorios;
- cliente HTTP (Dio);
- base de datos local (sqflite);
- motor de recomendaciones;
- manejo de errores.

**Componentes nativos y configuración por plataforma:**

| Aspecto | Android | iOS |
|---|---|---|
| Almacenamiento seguro | Android Keystore (EncryptedSharedPreferences) | Keychain |
| Google Sign-In | Credential Manager; cliente OAuth "Android" con paquete + SHA-1 | GoogleSignIn SDK; cliente OAuth "iOS", `GIDClientID` y URL scheme invertido en `Info.plist` (vía `GoogleOAuth.xcconfig`) |
| Red | Permisos `INTERNET` y `ACCESS_NETWORK_STATE`; `network_security_config` sólo en debug | ATS (HTTPS obligatorio por defecto) |
| Versión mínima | `minSdk = 24` (Android 7.0) | `IPHONEOS_DEPLOYMENT_TARGET = 15.0` |
| Conectividad | `ConnectivityManager` | `NWPathMonitor` (vía `connectivity_plus`) |

## 3. Endpoints usados

**Backend propio:**

| Endpoint | Origen | Uso en la app |
|---|---|---|
| `POST /register`, `POST /login` | Práctica 2 | Registro y login con usuario y contraseña |
| `GET/POST /tasks`, `GET/PUT/DELETE /tasks/<id>` | Práctica 2 | Pestaña *Tareas* (CRUD completo) |
| `POST /auth/google` | Nuevo | Recibe el ID token, lo valida con las llaves públicas de Google (`google-auth`) y comprueba `aud`, `iss`, expiración y `email_verified`. Crea o vincula la cuenta y emite el JWT |
| `GET /me` | Nuevo | Restaurar la sesión al abrir la app |
| `POST /logout` | Nuevo | Revocar el JWT (JTI en `revoked_tokens`) |
| `GET /me/favorites`, `PUT/DELETE /me/favorites/<key>` | Nuevo | Favoritos (REST directo) |
| `GET/POST/DELETE /me/history` | Nuevo | Historial |
| `POST /me/sync` | Nuevo | Aplicar la cola offline y devolver el estado del servidor |
| `GET /admin/users`, `/admin/users/<id>/history`, `/admin/users/<id>/favorites`, `PATCH /admin/users/<id>/role` | Nuevo | Panel de administrador. Si no eres admin: **403** |

**Open Library:**

| Endpoint | Uso |
|---|---|
| `GET /search.json?q=…&fields=…&limit=20` | búsqueda por texto |
| `GET /search.json?subject=…` y `?author=…` | candidatos para recomendaciones |
| `GET /works/{OLID}.json` | detalle: descripción y temas |
| `https://covers.openlibrary.org/b/id/{id}-{S\|M}.jpg` | portadas |

## 4. Modelo de datos

**Servidor (SQLAlchemy):**

| Tabla | Campos clave |
|---|---|
| `users` | `id`, `username`, `password_hash` (nullable para cuentas Google), `email`, `google_sub`, `display_name`, `role` (`user`/`admin`) |
| `tasks` | igual que en la Práctica 2 |
| `search_history` | `user_id`, `client_id` (UUID del dispositivo, único por usuario), `query`, `results_count`, `created_at` |
| `favorites` | `user_id`, `work_key` (único por usuario), `title`, `authors_json`, `subjects_json`, `cover_id`, `first_publish_year`, `deleted` (*tombstone*), `updated_at` |
| `processed_operations` | `user_id`, `op_id` (único), `status`. Garantiza idempotencia |
| `revoked_tokens` | `jti` |

**Dispositivo (SQLite, `LocalDb`):**

| Tabla | Contenido |
|---|---|
| `tasks` | copia de lectura de las tareas |
| `search_cache` | resultados de búsqueda y fecha |
| `books` | detalle de los libros abiertos |
| `history` | historial, con bandera `synced` |
| `favorites` | favoritos |
| `pending_ops` | cola FIFO de operaciones pendientes |
| `recommendations` | último resultado y su criterio |
| `meta` | última sincronización y última actualización de tareas |

Todas las tablas con datos personales usan `user_id` en la llave primaria.

## 5. Persistencia y sincronización

Ver la sección 3 del [README](../README.md#3-sincronización-y-estrategia-de-conflictos).

En resumen:
- **local primero** con cola compactada;
- `op_id` idempotente en el servidor;
- **last-write-wins** con *tombstones* para favoritos;
- el servidor es la fuente de verdad salvo para cambios aún pendientes;
- sincronización al iniciar, al reconectar, tras cada cambio y manual;
- reintentos exponenciales (2 a 32 s, 5 intentos).

**Cómo se evitan pérdidas y duplicados.** Una operación sólo se borra de la cola cuando el servidor devuelve un estado para su `op_id`. Si la respuesta se pierde, la app reenvía el mismo `op_id` y el servidor contesta `duplicate` sin aplicarla de nuevo. La prueba unitaria `respuesta perdida + reintento = sin duplicados ni pérdidas` y la prueba de backend `test_sync_es_idempotente` lo verifican.

## 6. Autenticación

1. **Usuario y contraseña** (Práctica 2): bcrypt y JWT HS256. El token expira en 24 h (configurable).
2. **Google:**
   1. `google_sign_in` 7 obtiene un **ID token** cuya audiencia es el client ID *Web* (`serverClientId`).
   2. El backend lo verifica criptográficamente con las llaves públicas de Google.
   3. Busca la cuenta por `google_sub` (o la vincula por correo verificado).
   4. Emite su **propio JWT**.

   El ID token nunca se guarda en el dispositivo.
3. **Sesión segura:**
   - El JWT y el perfil se guardan en Keystore/Keychain.
   - Al abrir la app se valida con `GET /me`. Sin red se conserva la sesión ya validada para consultar datos locales.
   - Si el servidor responde 401, la sesión se cierra.
   - `POST /logout` revoca el token y se cierra también la sesión de Google.
4. **Autorización:**
   - El decorador `admin_required` lee el rol desde la BD en cada petición.
   - Las rutas `/me/*` filtran por el `user_id` del token.
   - Pruebas: `test_admin_autorizado_y_usuario_denegado`, `test_usuario_no_puede_escalar_rol_desde_el_cliente` y `test_datos_aislados_por_usuario`.

## 7. Recomendaciones

Regla reproducible, explicada en la app y en el README (sección 4):

- favoritos ×3, búsquedas ×1;
- semillas: los 2 temas y el autor con más puntos;
- candidatos de Open Library sin los favoritos;
- orden por puntaje, luego ediciones y luego título.

Sin datos se muestran clásicos populares. El resultado se guarda en SQLite y se puede consultar sin conexión. Pruebas en `test/recommendation_engine_test.dart`.

## 8. Resultados

El detalle por escenario, con su captura, está en la [matriz de pruebas](matriz_pruebas.md).

### 8.1 Pruebas automatizadas

| Suite | Casos | Resultado |
|---|---|---|
| Backend (`pytest`): CRUD de la P2, Google, logout, idempotencia, LWW, aislamiento por usuario, admin/403 | 10 | 10/10 en local (SQLite) y en CI (Postgres real) |
| App (`flutter test`): recomendaciones, parseo y datos malformados, errores HTTP, cola y sincronización | 10 | 10/10 |
| `flutter analyze` | — | sin problemas |
| E2E (`integration_test/app_test.dart`), un mismo flujo con 10 escenarios incluido el de administrador | 1 flujo | Aprobado en las tres plataformas de la tabla siguiente |

Plataformas donde corrió la misma prueba E2E (run [45114468602](https://github.com/hernandezalvirdemariaguadalupe-cyber/AplicacionesMoviles/actions/runs/45114468602) de GitHub Actions y ejecución local):

| Plataforma | Dispositivo | Backend | Evidencia |
|---|---|---|---|
| iOS 26.5 | Simulador iPhone 17 Pro (CI, macOS) | Render (HTTPS) | `evidencias/ios`: 12 capturas y video |
| Android 7.0 (API 24) | Emulador (CI) | Render (HTTPS) | `evidencias/android_api24`: 12 capturas |
| Android 17 (API 37) | Emulador `Medium_Phone_API_37.0` | local y Render | `evidencias/android`, `evidencias/android_render` |

### 8.2 Pruebas manuales (Android 17, 29/11/2026)

- **Google:** inicio de sesión contra Render con el perfil "Acceso: Google"; la sesión se restaura tras forzar el cierre y "Cerrar sesión" regresa al login.
- **CRUD de la P2:** crear, completar y eliminar una tarea; el backend registró `POST 201`, `PUT 200` y `DELETE 200`.
- **Errores:** con modo avión, "Sin conexión" y botón Reintentar; con el backend apagado, reintentos con espera creciente ("Reintento 2/5") y recuperación automática. La app nunca se cerró.
- **Sin conexión y sincronización:** con modo avión real se agregaron 2 favoritos y se quitó 1 ("3 cambios en cola"); la cola sobrevivió a un reinicio de la app sin red. Al reconectar: *enviadas 3 · aplicadas 3 · duplicadas 0*. Consultado directamente, el servidor quedó con exactamente 2 favoritos y 1 búsqueda.
- **Reinicio:** favoritos, historial y recomendaciones persisten.
- **Aislamiento por cuenta:** la cuenta B no ve datos de la A; el backend responde 403 a B en `/admin/users/<id>/favorites` y `/history`, y 401 sin token.
- **Recomendaciones:** con 2 favoritos de Frank Herbert se generaron más de 3 sugerencias del mismo autor y temas, con su puntaje y la tarjeta del criterio.

### 8.3 Defectos encontrados

| Issue | Defecto | Estado |
|---|---|---|
| [#1](https://github.com/hernandezalvirdemariaguadalupe-cyber/AplicacionesMoviles/issues/1) | Android 7.0 no confiaba en el certificado HTTPS de Open Library (raíz ISRG Root X1 ausente) | Corregido en `6d9e1b7` |
| [#2](https://github.com/hernandezalvirdemariaguadalupe-cyber/AplicacionesMoviles/issues/2) | La columna `query` del historial ocultaba `Model.query` | Corregido en `c45ab09` |
| [#3](https://github.com/hernandezalvirdemariaguadalupe-cyber/AplicacionesMoviles/issues/3) | Deploy en Render sin el driver `psycopg` | Corregido en `a3df5e8` |
| [#4](https://github.com/hernandezalvirdemariaguadalupe-cyber/AplicacionesMoviles/issues/4) | En la E2E de iPhone un aviso tapaba "Cerrar sesión" | Corregido en `6d9e1b7` |

### 8.4 Limitaciones

Sin una Mac no se pudieron hacer pruebas manuales en iOS. En particular, el **inicio de sesión con Google en iOS** está configurado (cliente OAuth de iOS, `GIDClientID` y esquema de URL en `Info.plist`, client ID aceptado por el backend) pero sólo se demostró en Android, porque elegir una cuenta de Google en pantalla no se puede automatizar en CI. El resto de escenarios en iOS proviene de la prueba E2E en el simulador.

## 9. Conclusiones

Esta práctica me permitió transformar el cliente Android desarrollado en la Práctica 2 en una aplicación multiplataforma utilizando Flutter, logrando que funcionara tanto en Android como en iOS. Para ello, se reutilizó el backend desarrollado en Flask y se agregaron nuevas funcionalidades, como la búsqueda de libros mediante Open Library, el manejo de favoritos, el historial, las recomendaciones, el inicio de sesión con Google y la incorporación de un rol de administrador.

Uno de los aprendizajes más importantes fue implementar el funcionamiento de la aplicación sin conexión a Internet. Aprendí que es posible guardar primero los cambios en una base de datos local y posteriormente sincronizarlos con el servidor cuando se recupera la conexión. Para evitar problemas, se utilizó un identificador único por operación, lo que permitió realizar reintentos sin generar registros duplicados. Esto se comprobó mediante pruebas en modo avión, donde los tres cambios realizados sin conexión se sincronizaron correctamente al recuperar Internet, sin perder información ni duplicarla.

Otro aspecto importante fue comprender que la seguridad de una aplicación no debe depender únicamente de lo que se muestra en la interfaz. Aunque se oculte el acceso al administrador, es necesario que el servidor compruebe los permisos de cada usuario antes de permitir una operación. También se implementó la validación del token de Google desde el backend para garantizar que el inicio de sesión fuera seguro.

El uso de Flutter facilitó el desarrollo, ya que permitió compartir gran parte del código, la lógica y el diseño entre ambas plataformas. Sin embargo, fue necesario realizar algunas configuraciones específicas para Android y iOS, principalmente en los clientes OAuth de Google, los permisos de red y el almacenamiento seguro de información. Durante las pruebas también se presentó un problema en Android 7.0, donde la búsqueda en Open Library no funcionaba debido a que el sistema no reconocía el certificado HTTPS, por lo que fue necesario agregarlo a la aplicación.

Finalmente, una de las principales dificultades fue no contar con una computadora Mac para realizar las pruebas directamente en iOS. Para solucionarlo, utilicé GitHub Actions, que permitió compilar y probar la aplicación en un simulador de iPhone. A pesar de esto, quedaron pendientes algunas pruebas manuales en iOS, especialmente las relacionadas con el inicio de sesión de Google, que únicamente pude comprobar en Android. Como trabajo futuro, sería conveniente realizar estas pruebas en una Mac y completar la configuración de Google para que la aplicación pueda utilizarse fuera del modo de prueba.

En general, esta práctica me ayudó a reforzar mis conocimientos sobre el desarrollo de aplicaciones móviles, la integración entre frontend y backend, la sincronización de datos y la seguridad. También me permitió conocer las ventajas de utilizar Flutter para desarrollar aplicaciones multiplataforma y los retos que pueden presentarse al trabajar con diferentes sistemas operativos.

## 10. Referencias (APA 7)

- Flutter. (2026). *Flutter documentation*. Google. https://docs.flutter.dev/
- Google. (2026). *Authenticate with a backend server*. Google Identity. https://developers.google.com/identity/sign-in/android/backend-auth
- Google. (2026). *google_sign_in* (Versión 7.2.0) [Paquete de software]. pub.dev. https://pub.dev/packages/google_sign_in
- Internet Archive. (2026). *Open Library developers: APIs*. https://openlibrary.org/developers/api
- Pallets Projects. (2024). *Flask documentation* (Versión 3.0). https://flask.palletsprojects.com/
- Render. (2026). *Blueprint specification*. https://render.com/docs/blueprint-spec
- Tekartik. (2026). *sqflite* [Paquete de software]. pub.dev. https://pub.dev/packages/sqflite
- Kleppmann, M. (2017). *Designing data-intensive applications*. O'Reilly Media.

# SalvaBolsa — aplicación web y móvil

Aplicación Flutter de SalvaBolsa para web, Android e iOS: los vecinos descubren y rescatan bolsas sorpresa, y los comercios publican bolsas y validan retiros. Consume la API REST del repositorio backend SalvaBolsa (`/api/v1`).

## Requisitos

- Flutter 3.50.1 (Dart 3.14), la versión fijada en `.fvmrc`.
- Git.
- Chrome para la web.
- Android Studio solo para Android.

Con una versión anterior, `flutter pub get` falla porque `pubspec.yaml` exige `sdk: ^3.14.0`.

## Instalación

Con fvm, ejecuta estos comandos desde la carpeta del proyecto. `fvm install` lee la versión fijada en `.fvmrc`:

```powershell
dart pub global activate fvm
fvm install
fvm flutter pub get
```

Sin fvm, comprueba que `flutter --version` muestre Flutter 3.50.1 antes de ejecutar `flutter pub get`:

```powershell
flutter --version
flutter pub get
```

## Ejecutar contra el backend

La URL de la API se define al compilar con `--dart-define=API_URL=...`. Por defecto es `http://127.0.0.1:8000/api/v1`, según la constante `direccionApi` en `lib/services/cliente.dart`.

La web debe correr en `http://localhost:5173`, con el puerto fijado en `web_dev_config.yaml`, porque el backend solo acepta ese origen en CORS (`SALVABOLSA_WEB_ORIGINS`).

Para usar la API local:

```powershell
flutter run -d web-server --web-port=5173 --web-hostname=localhost
```

Para usar otro servidor, reemplaza `<servidor>` por su dominio:

```powershell
flutter run -d web-server --web-port=5173 --web-hostname=localhost --dart-define=API_URL=https://<servidor>/api/v1
```

Para Android, ver [docs/movil.md](docs/movil.md).

El backend se levanta según el README del repositorio SalvaBolsa (rama `develop`).

## Pruebas

Desde la carpeta del proyecto, ejecuta el análisis y las pruebas:

```powershell
flutter analyze
flutter test
```

Las pruebas de `test/` no necesitan levantar el backend: usan respuestas simuladas, incluida la API falsa de `test/apoyo/api_falsa.dart`.

Para correr un solo archivo:

```powershell
flutter test test/login_test.dart
```

## Estructura

- `lib/app/`: aplicación principal, rutas, tema e historial de navegación móvil.
- `lib/models/`: modelos de datos de bolsas, comercios, vecinos, compras, pedidos, finanzas y retiros.
- `lib/plataforma/`: integración móvil con almacenamiento seguro, GPS, escáner QR y apertura de la pasarela de pago.
- `lib/screens/publico/`: pantallas de inicio, ayuda, ingreso, registro, verificación de correo y recuperación de contraseña.
- `lib/screens/vecino/`: pantallas y reglas para descubrir bolsas, comprar, revisar rescates y editar el perfil.
- `lib/screens/comercio/`: pantallas y reglas para gestionar productos y bolsas, configurar el local y la cuenta de abono, consultar resumen y saldo, y validar retiros.
- `lib/services/`: cliente de la API, autenticación, operaciones del negocio y manejo de sesión, ubicación, pagos y credenciales.
- `lib/widgets/`: componentes compartidos de navegación, formularios, iconos, paginación y presentación.
- `test/`: pruebas de reglas, servicios y pantallas, con APIs falsas y otros apoyos.
- `docs/`: guía para ejecutar y compilar la aplicación en Android.
- `web/`: página de entrada, manifiesto e iconos de la aplicación web.
- `android/`: proyecto Android, configuración de Gradle, manifiestos y recursos nativos.
- `ios/`: proyecto de Xcode, configuración de Flutter, código de inicio, recursos y pruebas nativas de iOS.

## Ramas

El trabajo se integra en `develop`. La rama `main` no tiene la aplicación.

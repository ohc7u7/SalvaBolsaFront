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

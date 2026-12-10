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

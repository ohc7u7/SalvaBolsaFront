# Aplicación en Android

La misma app Flutter de la web, con la capa de plataforma del teléfono en `lib/plataforma/`.

- Teléfono por USB (recomendado): con el backend encendido en el PC,
  `adb reverse tcp:8000 tcp:8000 && adb reverse tcp:8090 tcp:8090` y luego `flutter run`.
  El teléfono usa `127.0.0.1` como el PC, sin cambiar `API_URL`.
- Emulador: `flutter run --dart-define=API_URL=http://10.0.2.2:8000/api/v1`.
- Teléfono por wifi: `API_URL=http://<IP del PC>:8000/api/v1` y el backend escuchando en `0.0.0.0`.
- APK de prueba: `flutter build apk --debug` → `build/app/outputs/flutter-apk/app-debug.apk`
  (`adb install -r` para instalarlo). El http sin cifrar solo se permite en debug.

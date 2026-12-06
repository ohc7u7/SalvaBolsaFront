# Aplicación en Android

La misma app Flutter de la web, con la capa de plataforma del teléfono en `lib/plataforma/`.

- Teléfono por USB (recomendado): con el backend encendido en el PC,
  `adb reverse tcp:8000 tcp:8000 && adb reverse tcp:8090 tcp:8090` y luego `flutter run`.
  El teléfono usa `127.0.0.1` como el PC, sin cambiar `API_URL`.
- Emulador: `flutter run --dart-define=API_URL=http://10.0.2.2:8000/api/v1`.
- Teléfono por wifi: `API_URL=http://<IP del PC>:8000/api/v1` y el backend escuchando en `0.0.0.0`.
- APK de prueba: `flutter build apk --debug` → `build/app/outputs/flutter-apk/app-debug.apk`
  (`adb install -r` para instalarlo). El http sin cifrar solo se permite en debug.

## Versión release

En release Android no permite http sin cifrar (`usesCleartextTraffic` solo está en el
manifiesto de debug), así que el backend local `http://127.0.0.1:8000` no responde.
La API debe ir por https y pasarse al compilar:

```
flutter build apk --release --dart-define=API_URL=https://<servidor>/api/v1
```

- Sin `--dart-define`, la app usa `http://127.0.0.1:8000/api/v1` y en release no conecta.
- La pasarela de pago también debe ser https.
- Por ahora el release se firma con la clave de debug (`android/app/build.gradle.kts`):
  sirve para probar en un teléfono, no para publicar en Google Play.

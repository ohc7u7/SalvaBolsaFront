/// Fuera del navegador: el acceso vive en memoria. En el teléfono,
/// `configurarMovil()` lo carga del almacén cifrado antes de arrancar y
/// asigna [alGuardar] para mantenerlo al día.
String? accesoGuardado;

/// Se llama con cada cambio del acceso guardado (null = borrar).
void Function(String? valor) alGuardar = (_) {};

String? leerAcceso() => accesoGuardado;
void guardarAcceso(String? token) {
  accesoGuardado = token;
  alGuardar(token);
}

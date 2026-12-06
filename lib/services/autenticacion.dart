import 'dart:async';

import 'cliente.dart';
import 'plataforma.dart';

/// Inicio y cierre de sesión (RF-03; #5 y #7).
extension Autenticacion on Cliente {
  /// Entra con correo y contraseña. Si falla, lanza [ErrorApi] con el
  /// mensaje del servidor (genérico ante credenciales inválidas).
  Future<void> iniciarSesion(String email, String password) async {
    final datos = await pedir(
      '/auth/login',
      metodo: 'POST',
      cuerpo: {'email': email, 'password': password},
      autenticado: false,
    );
    if (datos is! Map ||
        !sesion.entrar(
          datos['accessToken'] as String,
          renovacion: datos['refreshToken'] as String?,
        )) {
      throw errorInesperado;
    }
  }

  /// Cierra la sesión en el servidor y en la pestaña. La pestaña se cierra
  /// aunque el servidor no responda.
  Future<void> cerrarSesion() async {
    if (sesion.token == null) return;
    try {
      await pedir(
        '/auth/logout',
        metodo: 'POST',
      ).timeout(const Duration(seconds: 5));
    } catch (_) {
      // Sin conexión o sesión ya vencida: se cierra igual en la pestaña.
    } finally {
      sesion.cerrar();
      // En un teléfono compartido no quedan credenciales de esta persona.
      await Plataforma.credenciales.borrarTodo();
    }
  }
}

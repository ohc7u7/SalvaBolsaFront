import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'almacen.dart';

class CuentaPrueba {
  const CuentaPrueba(this.nombre, this.token);
  final String nombre, token;
  static List<CuentaPrueba> cargar() {
    if (!kDebugMode) return [];
    const datos = String.fromEnvironment('CUENTAS_PRUEBA', defaultValue: '[]');
    return [
      for (final fila in jsonDecode(datos))
        CuentaPrueba(fila['nombre'], fila['token']),
    ];
  }
}

class Sesion extends ChangeNotifier {
  Sesion() {
    if (!kDebugMode) return;
    final anterior = leerAcceso();
    if (anterior != null) entrar(anterior);
  }
  String? token, rol;
  bool vencida = false;
  bool _pedirIngreso = false;
  bool consumirSolicitudDeIngreso() {
    final pendiente = _pedirIngreso;
    _pedirIngreso = false;
    return pendiente;
  }

  Timer? _alarma;

  bool entrar(String acceso) {
    try {
      final partes = acceso.split('.');
      if (partes.length != 3) throw const FormatException();
      final datos = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(partes[1]))),
      );
      if (datos is! Map) throw const FormatException();
      final tipo = datos['rol'];
      final exp = datos['exp'];
      if (!['VECINO', 'COMERCIANTE'].contains(tipo) || exp is! int) {
        throw const FormatException();
      }
      final restante = DateTime.fromMillisecondsSinceEpoch(exp * 1000)
          .difference(DateTime.now());
      if (restante <= Duration.zero) throw const FormatException();
      _alarma?.cancel();
      token = acceso;
      rol = tipo;
      vencida = false;
      guardarAcceso(acceso);
      _alarma = Timer(restante, () => cerrar(vencio: true));
      notifyListeners();
      return true;
    } on FormatException {
      cerrar(vencio: true);
      return false;
    }
  }

  void cerrar({bool vencio = false}) {
    _alarma?.cancel();
    token = rol = null;
    vencida = vencio;
    _pedirIngreso = vencio;
    guardarAcceso(null);
    notifyListeners();
  }

  @override
  void dispose() {
    _alarma?.cancel();
    super.dispose();
  }
}

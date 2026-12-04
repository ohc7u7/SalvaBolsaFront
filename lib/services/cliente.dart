import 'dart:convert';

import 'package:http/http.dart' as http;

import 'sesion/sesion.dart';

const direccionApi = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://127.0.0.1:8000',
);

class ErrorApi implements Exception {
  const ErrorApi(this.estado, this.codigo, this.mensaje);
  final int estado;
  final String codigo, mensaje;
}

const errorInesperado = ErrorApi(
  0,
  'ERROR_DESCONOCIDO',
  'Ocurrió un error inesperado.',
);

/// Cualquier falla como ErrorApi, para mostrar su mensaje.
ErrorApi comoErrorApi(Object fallo) =>
    fallo is ErrorApi ? fallo : errorInesperado;

class Cliente {
  Cliente(this.sesion, this.httpCliente, {String direccion = direccionApi})
    : base = direccion.replaceFirst(RegExp(r'/+$'), '');
  final Sesion sesion;
  final http.Client httpCliente;
  final String base;
  Future<dynamic> pedir(
    String ruta, {
    String metodo = 'GET',
    Object? cuerpo,
    bool autenticado = true,
  }) async {
    final token = autenticado ? sesion.token : null;
    final solicitud = http.Request(metodo, Uri.parse(base + ruta));
    if (token != null) solicitud.headers['Authorization'] = 'Bearer $token';
    if (cuerpo != null) {
      solicitud.headers['Content-Type'] = 'application/json; charset=utf-8';
      solicitud.bodyBytes = utf8.encode(jsonEncode(cuerpo));
    }
    late http.Response respuesta;
    try {
      respuesta = await http.Response.fromStream(
        await httpCliente.send(solicitud),
      );
    } on http.ClientException {
      throw const ErrorApi(
        0,
        'SIN_CONEXION',
        'No se pudo conectar con el servidor.',
      );
    }
    if (respuesta.statusCode == 401 && token != null && token == sesion.token) {
      sesion.cerrar(vencio: true);
    }
    dynamic datos;
    if (respuesta.bodyBytes.isNotEmpty) {
      try {
        datos = jsonDecode(utf8.decode(respuesta.bodyBytes));
      } on FormatException {
        if (respuesta.statusCode < 400) {
          throw const ErrorApi(
            0,
            'RESPUESTA_INVALIDA',
            'No se pudo leer la respuesta.',
          );
        }
      }
    }
    if (respuesta.statusCode >= 400) {
      final error = datos is Map ? datos : {};
      throw ErrorApi(
        respuesta.statusCode,
        error['code'] ?? 'ERROR_DESCONOCIDO',
        error['message'] ?? 'Ocurrió un error inesperado.',
      );
    }
    return datos;
  }
}

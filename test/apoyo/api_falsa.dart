import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Backend en memoria con las reglas del contrato que usa M4.
class ApiFalsa {
  final plantillas = <String, Map<String, dynamic>>{};
  final perfiles = <String, Map<String, dynamic>>{
    'VECINO': {
      'usuarioId': 'v1',
      'nombre': 'Camila Rojas',
      'email': 'camila@example.invalid',
      'telefono': '+56912345678',
      'comuna': 'TEMUCO',
      'barrio': 'Barrio Uno',
      'preferencias': {
        'anticipacionRecordatorioMin': 30,
        'canales': ['EMAIL'],
      },
    },
  };
  final pedidos = <http.Request>[];
  final minutosHabilitados = {15, 30, 60};
  int siguiente = 1;
  Map<String, Object>? fallo; // Si no es null, toda llamada responde esto.

  http.Response _json(Object? cuerpo, [int estado = 200]) => http.Response(
    jsonEncode(cuerpo),
    estado,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  http.Response _error(int estado, String codigo, String mensaje) =>
      _json({'code': codigo, 'message': mensaje, 'details': []}, estado);

  late final cliente = MockClient((r) async {
    pedidos.add(r);
    if (fallo != null) {
      return _error(
        fallo!['estado'] as int,
        'ERROR',
        fallo!['mensaje'] as String,
      );
    }
    // La web usa /api/v1 por defecto; las reglas de abajo no lo repiten.
    final ruta = r.url.path.replaceFirst('/api/v1', '');
    final cuerpo = r.body.isEmpty ? null : jsonDecode(r.body);
    final ahora = DateTime.utc(2026, 12, 4, 17, 5).toIso8601String();

    if (ruta == '/vecinos/me' && r.method == 'GET') {
      return _json(perfiles['VECINO']);
    }
    if (ruta == '/vecinos/me' && r.method == 'PATCH') {
      final cambios = cuerpo as Map<String, dynamic>;
      final pref = cambios['preferencias'] as Map?;
      if (pref != null &&
          !minutosHabilitados.contains(pref['anticipacionRecordatorioMin'])) {
        return _error(
          422,
          'RECORDATORIO_NO_HABILITADO',
          'Esa anticipación no está disponible.',
        );
      }
      perfiles['VECINO']!.addAll(cambios);
      return _json(perfiles['VECINO']);
    }
    if (ruta == '/vecinos/me/metricas') {
      return _json({'bolsasRescatadas': 7, 'ahorroAcumulado': 15990});
    }

    const base = '/comercios/me/plantillas';
    if (ruta == base && r.method == 'GET') {
      final todas = r.url.queryParameters['incluirArchivadas'] == 'true';
      return _json([
        for (final p in plantillas.values)
          if (todas || p['archivada'] != true) p,
      ]);
    }
    if (ruta == base && r.method == 'POST') {
      final id = 'p${siguiente++}';
      plantillas[id] = {
        ...cuerpo as Map<String, dynamic>,
        'plantillaId': id,
        'archivada': false,
        'creadaEn': ahora,
        'actualizadaEn': ahora,
      };
      return _json(plantillas[id], 201);
    }
    final m = RegExp(r'^/comercios/me/plantillas/([^/]+)(/archivar)?$')
        .firstMatch(ruta);
    if (m != null) {
      final p = plantillas[m[1]];
      if (p == null) return _error(404, 'NO_ENCONTRADO', 'No existe.');
      if (m[2] != null) {
        p['archivada'] = true;
        return _json(p);
      }
      if (r.method == 'PUT') {
        if (p['archivada'] == true) {
          return _error(
            409,
            'TRANSICION_NO_PERMITIDA',
            'La plantilla está archivada.',
          );
        }
        p.addAll(cuerpo as Map<String, dynamic>);
        return _json(p);
      }
      return _json(p);
    }
    return _error(404, 'NO_ENCONTRADO', 'Ruta desconocida.');
  });

  int contar(String metodo, String ruta) => pedidos
      .where(
        (r) =>
            r.method == metodo &&
            r.url.path.replaceFirst('/api/v1', '') == ruta,
      )
      .length;
}

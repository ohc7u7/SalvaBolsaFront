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

  /// Bolsas de Descubrir (#25) y la hora del servidor que se informa.
  final cercanas = <Map<String, dynamic>>[];
  String horaServidor = '2026-12-04T17:05:00-03:00';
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
    final ruta = r.url.path;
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

    if (ruta == '/publicaciones/cercanas') return _cercanas(r);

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

  // Reglas de #25 que usa la web: origen, zona, búsqueda, categorías y
  // páginas desde 0.
  http.Response _cercanas(http.Request r) {
    final p = r.url.queryParametersAll;
    String? uno(String clave) => p[clave]?.single;
    final lat = double.tryParse(uno('lat') ?? '');
    final String origen;
    if (lat != null) {
      if (lat > -38.5 || lat < -39) {
        return _error(
          422,
          'FUERA_DE_ZONA_PILOTO',
          'Salva Bolsa opera solo en Temuco y Padre Las Casas',
        );
      }
      origen = 'GPS_DISPOSITIVO';
    } else if (r.headers['authorization'] != null) {
      origen = 'COMUNA_PERFIL';
    } else if (uno('comuna') != null) {
      origen = 'COMUNA_PARAMETRO';
    } else {
      return _error(
        422,
        'UBICACION_REQUERIDA',
        'Elige una comuna de la zona piloto para ver bolsas cercanas',
      );
    }
    final q = (uno('q') ?? '').toLowerCase();
    final elegidas = p['categorias'] ?? const [];
    final todas = [
      for (final b in cercanas)
        if ((elegidas.isEmpty || elegidas.contains(b['categoria'])) &&
            (b['comercio']['nombreComercial'] as String).toLowerCase().contains(
              q,
            ))
          b,
    ];
    final pagina = int.parse(uno('page') ?? '0');
    final tamano = int.parse(uno('size') ?? '20');
    return _json({
      'items': todas.skip(pagina * tamano).take(tamano).toList(),
      'meta': {
        'page': pagina,
        'size': tamano,
        'totalItems': todas.length,
        'totalPages': (todas.length + tamano - 1) ~/ tamano,
      },
      'origenUbicacion': origen,
      'horaServidor': horaServidor,
    });
  }

  int contar(String metodo, String ruta) =>
      pedidos.where((r) => r.method == metodo && r.url.path == ruta).length;
}

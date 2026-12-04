import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Backend en memoria con las reglas del contrato que usa M4.
class ApiFalsa {
  final plantillas = <String, Map<String, dynamic>>{};

  /// Borradores de "Crear una bolsa similar" por publicación. "ajena" es de
  /// otro comercio e "invalido" no es un id válido.
  final similares = <String, Map<String, dynamic>>{};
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

  /// Pedidos del vecino (#41), del más reciente al más antiguo.
  final rescates = <Map<String, dynamic>>[];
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

    if (ruta == '/vecinos/me/pedidos') {
      final q = r.url.queryParameters;
      const activos = {'RESERVADA', 'CONFIRMADA'};
      final estado = q['estado'];
      final lista = [
        for (final p in rescates)
          if ((q['grupo'] == 'ACTIVOS') == activos.contains(p['estado']) &&
              (estado == null || p['estado'] == estado))
            p,
      ];
      final page = int.parse(q['page']!), size = int.parse(q['size']!);
      return _json({
        'items': lista.skip(page * size).take(size).toList(),
        'meta': {
          'page': page,
          'size': size,
          'totalItems': lista.length,
          'totalPages': (lista.length + size - 1) ~/ size,
        },
      });
    }

    final similar = RegExp(r'^/comercios/me/publicaciones/([^/]+)/similar$')
        .firstMatch(ruta);
    if (similar != null) {
      final id = similar[1]!;
      if (id == 'invalido') {
        return _error(400, 'VALIDACION_ESQUEMA', 'Id inválido.');
      }
      if (id == 'ajena') {
        return _error(403, 'RECURSO_AJENO', 'Es de otro comercio.');
      }
      final b = similares[id];
      return b == null
          ? _error(404, 'RECURSO_NO_ENCONTRADO', 'No existe.')
          : _json(b);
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

/// Pedido de Mis rescates con los datos del contrato.
Map<String, dynamic> pedidoFalso(
  String id,
  String estado, {
  String comercio = 'Panadería Los Aromos',
  List<int> precios = const [2990],
  DateTime? retencionExpiraEn,
  List<Map<String, dynamic>> reembolsos = const [],
}) => {
  'pedidoId': id,
  'numeroPedido': 'P-20260924-$id',
  'estado': estado,
  'insignia': const {
    'RESERVADA': 'En carrito',
    'CONFIRMADA': 'Pagado · Pendiente de retiro',
    'RETIRADA': 'Retirado',
    'EXPIRADA_NO_SHOW': 'No retirado',
    'ANULADA': 'Anulado',
    'CANCELADA_REEMBOLSADA': 'Cancelado · Reembolsado',
  }[estado],
  'comercio': {
    'comercioId': 'c1',
    'nombreComercial': comercio,
    'direccion': 'Av. Alemania 0845',
    'comuna': 'TEMUCO',
  },
  'items': [
    for (final (i, precio) in precios.indexed)
      {
        'itemId': '$id-$i',
        'bolsaId': 'b$i',
        'publicacionId': 'o$i',
        'categoria': 'PANADERIA_PASTELERIA',
        'nombre': 'Bolsa de pan $i',
        'precioRemate': precio,
        'valorMinimoGarantizado': 9500,
        'estadoBolsa': 'RESERVADA',
      },
  ],
  'total': precios.fold(0, (a, b) => a + b),
  'ventana': {
    'inicio': '2026-09-24T19:00:00-03:00',
    'fin': '2026-09-24T20:15:00-03:00',
    'limiteRetiro': '2026-09-24T20:30:00-03:00',
    'corteCierre': '2026-09-24T21:00:00-03:00',
  },
  'retencionExpiraEn': ?retencionExpiraEn?.toUtc().toIso8601String(),
  'credencialDisponible': estado == 'CONFIRMADA',
  'reembolsos': reembolsos,
  'creadoEn': '2026-09-24T18:02:00-03:00',
  'actualizadoEn': '2026-09-24T18:02:00-03:00',
};

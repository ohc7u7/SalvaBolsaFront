import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salvabolsa/app/aplicacion.dart';
import 'package:salvabolsa/services/sesion/almacen.dart';

import '../apoyo/api_falsa.dart';
import '../sesion_cliente_test.dart' show tokenPrueba;
import 'm4_pantallas_test.dart' show campo, ir, pulsar;

// 12:00 del 4 de diciembre en Chile.
DateTime mediodia() => DateTime.utc(2026, 12, 4, 15);

Map<String, dynamic> producto(
  String id,
  String nombre, {
  bool archivada = false,
}) => {
  'plantillaId': id,
  'nombre': nombre,
  'categoria': 'PANADERIA_PASTELERIA',
  'descripcionContenido': 'Pan del día',
  'alergenos': ['GLUTEN'],
  'valorReferencia': 9500,
  'archivada': archivada,
  'creadaEn': '2026-12-04T12:00:00Z',
  'actualizadaEn': '2026-12-04T12:00:00Z',
};

Map<String, dynamic> similar(String plantilla, String inicio, String fin) => {
  'publicacionOrigenId': 'x',
  'horarioValido': fin.compareTo('12:00') > 0,
  'borrador': {
    'plantillaId': plantilla,
    'cantidad': 4,
    'valorMinimoGarantizado': 9500,
    'precioRemate': 2990,
    'ventanaInicio': '2026-12-04T$inicio:00-03:00',
    'ventanaFin': '2026-12-04T$fin:00-03:00',
  },
};

Future<ApiFalsa> abrir(
  WidgetTester t,
  String ruta, {
  String rol = 'COMERCIANTE',
  double ancho = 1280,
  double alto = 1800,
}) async {
  t.view.physicalSize = Size(ancho, alto);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final api = ApiFalsa()
    ..plantillas['p1'] = producto('p1', 'Bolsa de pan')
    ..plantillas['p2'] = producto('p2', 'Bolsa de lácteos', archivada: true)
    ..similares['vigente'] = similar('p1', '19:00', '20:15')
    ..similares['vencida'] = similar('p2', '10:00', '11:00');
  guardarAcceso(tokenPrueba(rol, 600));
  await t.pumpWidget(
    Aplicacion(inicial: ruta, transporte: api.cliente, reloj: mediodia),
  );
  await t.pumpAndSettle();
  return api;
}

String texto(int i) =>
    (campo(i).evaluate().single.widget as TextField).controller!.text;
bool enfocado(int i) =>
    (campo(i).evaluate().single.widget as TextField).focusNode!.hasFocus;

void main() {
  setUp(() => guardarAcceso(null));

  testWidgets('copia los datos, calcula y revisa sin publicar', (t) async {
    final api = await abrir(t, '/comercio/bolsas/vigente/similar');
    expect(find.text('1 DE 2'), findsOneWidget);
    expect(find.text('Bolsa de pan'), findsOneWidget);
    expect(
      [for (var i = 0; i < 5; i++) texto(i)],
      ['4', '9500', '2990', '19:00', '20:15'],
    );
    expect(find.text('68 %'), findsOneWidget);
    expect(find.text(r'$11.960'), findsOneWidget);
    expect(
      find.text('El producto original ya no está disponible.'),
      findsNothing,
    );

    // $4.800 rechazado y $4.750 aceptado, como en el contrato.
    await t.enterText(campo(2), '4800');
    await pulsar(t, find.text('Revisar publicación'));
    expect(
      find.text('El descuento debe ser de al menos 50 %.'),
      findsOneWidget,
    );
    expect(find.text('49 %'), findsOneWidget);
    expect(enfocado(2), isTrue);

    await t.enterText(campo(2), '4.750');
    await pulsar(t, find.text('Revisar publicación'));
    expect(find.textContaining('No encontramos errores'), findsOneWidget);
    expect(find.text('50 %'), findsOneWidget);
    expect(find.text(r'$19.000'), findsOneWidget);

    // Al cambiar algo, el aviso desaparece.
    await t.enterText(campo(0), '5');
    await t.pumpAndSettle();
    expect(find.textContaining('No encontramos errores'), findsNothing);

    // Un horario que termina antes de empezar.
    await t.enterText(campo(4), '18:00');
    await pulsar(t, find.text('Revisar publicación'));
    expect(find.text('El fin debe ser después del inicio.'), findsOneWidget);
    expect(enfocado(4), isTrue);
    expect(api.pedidos.where((r) => r.method != 'GET'), isEmpty);

    await pulsar(t, find.text('Cancelar'));
    expect(find.text('Bolsas'), findsWidgets);
    expect(find.text('Crear una bolsa similar'), findsNothing);
  });

  testWidgets('horario vencido y producto archivado se avisan al abrir', (
    t,
  ) async {
    await abrir(t, '/comercio/bolsas/vencida/similar', ancho: 390);
    expect(
      find.text('El producto original ya no está disponible.'),
      findsOneWidget,
    );
    expect(find.text('Elige un producto guardado.'), findsOneWidget);
    expect(find.text('Elige un producto'), findsOneWidget);
    expect(
      find.text('Este horario ya terminó hoy. Elige uno nuevo.'),
      findsOneWidget,
    );
    expect(find.text('Bolsa de lácteos'), findsNothing);

    await pulsar(t, find.text('Revisar publicación'));
    final foco = FocusManager.instance.primaryFocus!.context!;
    expect(
      foco.findAncestorWidgetOfExactType<DropdownButtonFormField<String>>(),
      isNotNull,
    );

    await pulsar(t, find.text('Elige un producto'));
    await pulsar(t, find.text('Bolsa de pan').last);
    await t.enterText(campo(3), '13:00');
    await t.enterText(campo(4), '14:30');
    await pulsar(t, find.text('Revisar publicación'));
    expect(find.textContaining('No encontramos errores'), findsOneWidget);
    expect(find.text('Elige un producto guardado.'), findsNothing);
  });

  testWidgets('ajena, inexistente o inválida: mismo mensaje', (t) async {
    await abrir(t, '/comercio/bolsas/ajena/similar');
    expect(find.text('No encontramos esta publicación'), findsOneWidget);
    for (final id in ['nada', 'invalido']) {
      ir(t, '/comercio/bolsas/$id/similar');
      await t.pumpAndSettle();
      expect(find.text('No encontramos esta publicación'), findsOneWidget);
    }
    await pulsar(t, find.text('Ver mis bolsas'));
    expect(find.text('Estamos preparando esta sección.'), findsOneWidget);
  });

  testWidgets('error del servidor se puede reintentar', (t) async {
    final api = ApiFalsa()..fallo = {'estado': 500, 'mensaje': 'Falla interna'};
    t.view.physicalSize = const Size(1280, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    api.similares['vigente'] = similar('p1', '19:00', '20:15');
    api.plantillas['p1'] = producto('p1', 'Bolsa de pan');
    guardarAcceso(tokenPrueba('COMERCIANTE', 600));
    await t.pumpWidget(
      Aplicacion(
        inicial: '/comercio/bolsas/vigente/similar',
        transporte: api.cliente,
        reloj: mediodia,
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Falla interna'), findsOneWidget);
    api.fallo = null;
    await pulsar(t, find.text('Reintentar'));
    expect(find.text('68 %'), findsOneWidget);
  });

  testWidgets('un vecino no puede verla', (t) async {
    final api = await abrir(
      t,
      '/comercio/bolsas/vigente/similar',
      rol: 'VECINO',
    );
    expect(find.text('No puedes ver esta página'), findsOneWidget);
    expect(api.contar('GET', '/comercios/me/publicaciones/vigente/similar'), 0);
  });

  testWidgets('un h1 y botones de 44 px', (t) async {
    await abrir(t, '/comercio/bolsas/vigente/similar', ancho: 390);
    final h1 = t.getSemantics(find.text('Crear una bolsa similar'));
    expect(h1.getSemanticsData().headingLevel, 1);
    for (final etiqueta in ['Bolsas', 'Revisar publicación', 'Cancelar']) {
      final boton = find
          .ancestor(
            of: find.text(etiqueta).last,
            matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
          )
          .first;
      expect(
        t.getSize(boton).height,
        greaterThanOrEqualTo(44),
        reason: etiqueta,
      );
    }
    for (var i = 0; i < 5; i++) {
      expect(t.getSize(campo(i)).height, greaterThanOrEqualTo(44));
    }
  });
}

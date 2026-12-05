import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salvabolsa/services/sesion/almacen.dart';
import 'package:salvabolsa/widgets/iconos.dart';

import '../apoyo/api_dinero.dart';
import 'm12_dinero_test.dart' show abrir, boton, enfocado, escribir;
import 'm4_pantallas_test.dart' as m4 show abrir;
import 'm4_pantallas_test.dart' show pulsar;
import 'm7_paridad_pantallas_test.dart' show direccion;

Future<void> elegir(WidgetTester t, int i, String opcion) async {
  await pulsar(t, find.byType(DropdownButtonFormField<String>).at(i));
  await pulsar(t, find.text(opcion).last);
}

void main() {
  setUp(() => guardarAcceso(null));

  testWidgets('resumen: cifras de la semana, retiros de hoy y accesos', (
    t,
  ) async {
    await abrir(t, '/comercio/resumen');
    expect(find.text('Resumen semanal'), findsWidgets);
    expect(find.textContaining('Semana del 30 nov al 6 dic'), findsOneWidget);
    expect(find.text('\$5.433'), findsOneWidget);
    expect(find.text('1 · \$2.990 liberados'), findsOneWidget);
    expect(find.text('1 · 70 % de \$3.490 = \$2.443'), findsOneWidget);
    expect(find.text('19:00–20:15 · límite 20:30'), findsOneWidget);
    expect(find.text('Camila R. · 2 bolsas · \$5.980'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Validar retiro del pedido P-20261204-0184'),
      findsOneWidget,
    );
    await pulsar(t, boton('Validar retiro').last);
    expect(direccion(t).path, '/comercio/validar');
  });

  for (final (texto, ruta) in [
    ('Crear una bolsa', '/comercio/bolsas/nueva'),
    ('Ver bolsas', '/comercio/bolsas'),
    ('Productos guardados', '/comercio/productos'),
  ]) {
    testWidgets('resumen: "$texto" lleva a $ruta', (t) async {
      await abrir(t, '/comercio/resumen', ancho: 390);
      await pulsar(t, boton(texto));
      expect(direccion(t).path, ruta);
    });
  }

  testWidgets('resumen: semana vacía', (t) async {
    final api = ApiDinero()
      ..resumen = {
        ...resumenFalso(),
        'ingresosBrutosLiberados': 0,
        'retirosValidados': {'cantidad': 0, 'montoLiberado': 0},
        'compensacionesNoRetiro': {
          'cantidad': 0,
          'montoPedidos': 0,
          'montoLiberado': 0,
        },
        'bolsasVendidas': 0,
        'bolsasRetiradas': 0,
        'bolsasNoRetiradas': 0,
        'retirosPendientesHoy': [],
      };
    await abrir(t, '/comercio/resumen', api: api);
    expect(find.textContaining('aún no tienes ventas'), findsOneWidget);
    expect(find.text('\$0'), findsOneWidget);
    expect(find.text('No tienes retiros pendientes hoy.'), findsOneWidget);
  });

  testWidgets('resumen: error con reintentar', (t) async {
    final caida = ApiDinero()..resumen = null;
    await abrir(t, '/comercio/resumen', api: caida);
    expect(find.text('Ocurrió un error inesperado.'), findsOneWidget);
    caida.resumen = resumenFalso();
    await pulsar(t, boton('Reintentar'));
    expect(find.text('\$5.433'), findsOneWidget);
  });

  testWidgets('saldo: movimientos con signo, estado y páginas', (t) async {
    final api = ApiDinero();
    api.movimientos.addAll([
      movimientoFalso(
        1,
        tipo: 'TRANSFERENCIA',
        monto: -7433,
        estado: 'EN_TRANSFERENCIA',
        conPedido: false,
      ),
      for (var i = 2; i <= 25; i++) movimientoFalso(i),
    ]);
    await abrir(t, '/comercio/saldo', api: api);
    expect(find.text('Movimientos'), findsOneWidget);
    expect(find.text('Transferencia a tu cuenta'), findsOneWidget);
    expect(find.text('-\$7.433'), findsOneWidget);
    expect(find.text('+\$2.990'), findsNWidgets(19));
    expect(find.text('4 dic 2026, 19:31 · Pedido P-20261204-0002'), findsOne);
    expect(find.text('Página 1 de 2'), findsOneWidget);
    await pulsar(t, boton('Siguiente'));
    expect(direccion(t).toString(), '/comercio/saldo?movimientos=2');
    expect(find.text('Página 2 de 2'), findsOneWidget);
    expect(find.text('+\$2.990'), findsNWidgets(5));
    expect(api.pedidos.last.url.queryParameters, containsPair('page', '1'));
    await pulsar(t, boton('Anterior'));
    expect(direccion(t).toString(), '/comercio/saldo');
  });

  testWidgets('saldo: sin movimientos muestra un estado vacío', (t) async {
    await abrir(t, '/comercio/saldo');
    expect(find.textContaining('Aún no tienes movimientos'), findsOneWidget);
  });

  testWidgets('perfil del local: ve y edita sus datos, con horas a elegir', (
    t,
  ) async {
    final api = await abrir(t, '/comercio/local');
    expect(find.text('Panadería Los Aromos'), findsOneWidget);
    expect(find.text('Av. Alemania 0845, Temuco'), findsOneWidget);
    expect(find.text('+56 9 9123 4567'), findsOneWidget);
    expect(find.text('19:00–20:15'), findsOneWidget);
    expect(find.text('Cuenta corriente ****4821'), findsOneWidget);

    await pulsar(t, boton('Editar datos'));
    expect(enfocado(0), isTrue);
    // Sin cambios no se envía nada.
    await pulsar(t, boton('Guardar cambios'));
    expect(api.cambiosLocal, isEmpty);
    expect(find.text('No había cambios que guardar.'), findsOneWidget);

    await pulsar(t, boton('Editar datos'));
    await escribir(t, 0, '');
    await escribir(t, 2, '2123');
    await pulsar(t, boton('Guardar cambios'));
    expect(find.text('Escribe el nombre del comercio.'), findsOneWidget);
    expect(enfocado(0), isTrue);
    expect(api.cambiosLocal, isEmpty);

    await escribir(t, 0, 'Panadería Los Aromos 2');
    await escribir(t, 2, '987654321');
    // Horas: cierre 20:00 borra el fin 20:15, que ya no cabe.
    await elegir(t, 1, '20:00');
    await elegir(t, 3, '19:45');
    await pulsar(t, boton('Guardar cambios'));
    expect(api.cambiosLocal.single, {
      'nombreComercial': 'Panadería Los Aromos 2',
      'telefonoContacto': '+56987654321',
      'horaCierre': '20:00',
      'horarioHabitualRetiro': {'inicio': '19:00', 'fin': '19:45'},
    });
    expect(find.text('Datos del local guardados.'), findsOneWidget);
    expect(find.text('Panadería Los Aromos 2'), findsOneWidget);
    expect(find.text('19:00–19:45'), findsOneWidget);
  });

  testWidgets('perfil del local: rechazos del servidor junto al campo', (
    t,
  ) async {
    final api = ApiDinero()..pendientesDeRetiro = true;
    await abrir(t, '/comercio/local', api: api, ancho: 390);
    await pulsar(t, boton('Editar datos'));
    await elegir(t, 1, '21:30');
    await pulsar(t, boton('Guardar cambios'));
    expect(find.text(errorRestringidoTexto), findsOneWidget);
    expect(
      find.text('Hay operaciones pendientes que impiden estos cambios.'),
      findsOneWidget,
    );
    expect(api.perfil['horaCierre'], '21:00');

    api.pendientesDeRetiro = false;
    await elegir(t, 1, '21:00');
    await escribir(t, 1, 'Calle Falsa 123');
    await pulsar(t, boton('Guardar cambios'));
    expect(
      find.text(
        'No pudimos ubicar la dirección. Corrígela e inténtalo de nuevo.',
      ),
      findsOneWidget,
    );
    expect(enfocado(1), isTrue);
    await pulsar(t, boton('Cancelar'));
    expect(find.text('Av. Alemania 0845, Temuco'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('el vecino ve el carrito en el encabezado', (t) async {
    await m4.abrir(t, '/vecino/perfil', 'VECINO');
    final carrito = find.bySemanticsLabel('Carrito');
    expect(carrito, findsOneWidget);
    final boton = find.ancestor(
      of: find.byIcon(Lucide.shoppingCart),
      matching: find.byType(TextButton),
    );
    expect(t.getSize(boton).height, greaterThanOrEqualTo(44));
    await pulsar(t, carrito);
    expect(direccion(t).path, '/vecino/carrito');
  });

  testWidgets('el comercio no ve el carrito', (t) async {
    await abrir(t, '/comercio/resumen');
    expect(find.bySemanticsLabel('Carrito'), findsNothing);
  });
}

const errorRestringidoTexto =
    'No puedes cambiarlo con pedidos pendientes de retiro o con un retiro '
    'de fondos en curso.';

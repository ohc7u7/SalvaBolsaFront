import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salvabolsa/app/aplicacion.dart';
import 'package:salvabolsa/services/plataforma.dart';
import 'package:salvabolsa/services/sesion/almacen.dart';

import '../apoyo/api_falsa.dart';
import '../sesion_cliente_test.dart' show tokenPrueba;
import 'm11_compra_test.dart' show ruta;
import 'm4_pantallas_test.dart' show pulsar;

/// Abre la app como en un teléfono de 412 × 915.
Future<ApiFalsa> abrirMovil(
  WidgetTester t,
  String inicial, [
  String? rol,
]) async {
  Plataforma.movil = true;
  addTearDown(() => Plataforma.movil = false);
  t.view.physicalSize = const Size(412, 915);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final api = ApiFalsa();
  guardarAcceso(rol == null ? null : tokenPrueba(rol, 600));
  await t.pumpWidget(Aplicacion(inicial: inicial, transporte: api.cliente));
  await t.pumpAndSettle();
  return api;
}

Future<void> atras(WidgetTester t) async {
  await t.binding.handlePopRoute();
  await t.pumpAndSettle();
}

void main() {
  setUp(() => guardarAcceso(null));

  testWidgets('Atrás de Android vuelve a la página padre', (t) async {
    await abrirMovil(t, '/vecino/perfil/datos', 'VECINO');
    await atras(t);
    expect(ruta(t), '/vecino/perfil');
  });

  testWidgets('la flecha de la barra superior reemplaza a Volver', (t) async {
    await abrirMovil(t, '/vecino/perfil/datos', 'VECINO');
    expect(find.textContaining('Volver a'), findsNothing);
    await pulsar(t, find.byTooltip('Atrás'));
    expect(ruta(t), '/vecino/perfil');
  });

  testWidgets('sin pie ni menú de la web', (t) async {
    await abrirMovil(t, '/vecino/descubrir', 'VECINO');
    expect(find.text('Para vecinos'), findsNothing);
    expect(find.text('Ayuda'), findsNothing);
    expect(find.text('Salir'), findsNothing);
  });

  testWidgets('reclama el Atrás predictivo solo fuera de las pestañas raíz', (
    t,
  ) async {
    final avisos = <bool>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (llamada) async {
        if (llamada.method == 'SystemNavigator.setFrameworkHandlesBack') {
          avisos.add(llamada.arguments as bool);
        }
        return null;
      },
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    // Flutter solo avisa a Android con la app activa.
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await abrirMovil(t, '/vecino/perfil/datos', 'VECINO');
    expect(avisos.last, isTrue);
    await atras(t);
    expect(ruta(t), '/vecino/perfil');
    expect(avisos.last, isFalse);
  });

  testWidgets('el comercio navega con la barra inferior', (t) async {
    await abrirMovil(t, '/comercio/ayuda', 'COMERCIANTE');
    expect(find.text('Portal del comercio'), findsNothing);
    for (final opcion in ['Resumen', 'Bolsas', 'Validar', 'Saldo', 'Más']) {
      expect(find.text(opcion), findsWidgets, reason: opcion);
    }
    await pulsar(t, find.text('Validar'));
    expect(ruta(t), '/comercio/validar');
  });

  testWidgets('Más ofrece Productos, Perfil del local y Ayuda', (t) async {
    await abrirMovil(t, '/comercio/validar', 'COMERCIANTE');
    await pulsar(t, find.text('Más'));
    for (final opcion in ['Productos', 'Perfil del local', 'Ayuda']) {
      expect(find.text(opcion), findsOneWidget, reason: opcion);
    }
    await pulsar(t, find.text('Productos'));
    expect(ruta(t), '/comercio/productos');
    await atras(t);
    expect(ruta(t), '/comercio/resumen');
  });

  testWidgets('Atrás con Más abierto solo lo cierra', (t) async {
    await abrirMovil(t, '/comercio/validar', 'COMERCIANTE');
    await pulsar(t, find.text('Más'));
    await atras(t);
    expect(find.text('Perfil del local'), findsNothing);
    expect(ruta(t), '/comercio/validar');
  });

  testWidgets('sin sesión el inicio es una bienvenida', (t) async {
    await abrirMovil(t, '/');
    expect(find.text('Crear cuenta'), findsOneWidget);
    expect(find.text('Tengo un comercio'), findsOneWidget);
    await pulsar(t, find.text('Entrar'));
    expect(ruta(t), '/entrar');
    await atras(t);
    expect(ruta(t), '/');
  });

  testWidgets('con sesión el inicio lleva a la pestaña del rol', (t) async {
    await abrirMovil(t, '/', 'VECINO');
    expect(ruta(t), '/vecino/descubrir');
  });
}

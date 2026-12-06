import 'package:flutter_test/flutter_test.dart';
import 'package:salvabolsa/services/sesion/memoria.dart';
import 'package:salvabolsa/services/sesion/sesion.dart';

import 'sesion_cliente_test.dart' show tokenPrueba;

void main() {
  final valores = <String?>[];
  setUp(() {
    valores.clear();
    accesoGuardado = null;
    alGuardar = valores.add;
  });
  tearDown(() {
    accesoGuardado = null;
    alGuardar = (_) {};
  });

  test('guardar avisa al almacén del teléfono', () {
    guardarAcceso('x');
    guardarAcceso(null);
    expect(valores, ['x', null]);
    expect(accesoGuardado, isNull);
  });

  test('restaura la sesión guardada', () {
    accesoGuardado = tokenPrueba('VECINO', 600);
    final sesion = Sesion();
    expect(sesion.rol, 'VECINO');
    sesion.dispose();
  });

  test('acceso vencido al reabrir pide entrar', () {
    accesoGuardado = tokenPrueba('VECINO', -1);
    final sesion = Sesion();
    expect(sesion.token, isNull);
    expect(sesion.vencida, isTrue);
    expect(valores.last, isNull);
    sesion.dispose();
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:salvabolsa/app/historial.dart';

void main() {
  late HistorialMovil h;
  setUp(() => h = HistorialMovil());

  test('Atrás lleva a la pantalla visitada antes', () {
    h
      ..registrar('/')
      ..registrar('/entrar')
      ..registrar('/recuperar-password');
    expect(h.anterior(), '/entrar');
  });

  test('conserva los filtros de la dirección', () {
    h
      ..registrar('/vecino/descubrir?categoria=pan')
      ..registrar('/vecino/descubrir/b1');
    expect(h.anterior(), '/vecino/descubrir?categoria=pan');
  });

  test('al volver se olvida lo que quedó adelante', () {
    h
      ..registrar('/comercio/productos')
      ..registrar('/comercio/productos/p1')
      ..registrar('/comercio/productos/p1/editar')
      ..registrar('/comercio/productos/p1');
    expect(h.anterior(), '/comercio/productos');
  });

  test('una pestaña raíz empieza el historial de nuevo', () {
    h
      ..registrar('/vecino/perfil/datos')
      ..registrar('/vecino/rescates');
    expect(h.anterior(), isNull);
  });

  test('recargar la misma pantalla no la repite', () {
    h
      ..registrar('/entrar')
      ..registrar('/recuperar-password')
      ..registrar('/recuperar-password');
    expect(h.anterior(), '/entrar');
  });

  test('sin pantalla anterior no hay a dónde volver', () {
    h.registrar('/vecino/perfil/datos');
    expect(h.anterior(), isNull);
  });
}

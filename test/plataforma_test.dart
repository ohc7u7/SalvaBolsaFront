import 'package:flutter_test/flutter_test.dart';
import 'package:salvabolsa/services/plataforma.dart';

void main() {
  test('la web y las pruebas no son móvil por defecto', () {
    expect(Plataforma.movil, isFalse);
  });
}

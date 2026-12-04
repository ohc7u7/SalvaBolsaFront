import 'package:flutter_test/flutter_test.dart';
import 'package:salvabolsa/app/aplicacion.dart';

void main() {
  testWidgets('muestra el nombre de la aplicación', (tester) async {
    await tester.pumpWidget(const Aplicacion());

    expect(find.text('SalvaBolsa'), findsOneWidget);
  });
}

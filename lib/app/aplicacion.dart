import 'package:material_ui/material_ui.dart';

class Aplicacion extends StatelessWidget {
  const Aplicacion({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'SalvaBolsa',
      home: Scaffold(body: Center(child: Text('SalvaBolsa'))),
    );
  }
}

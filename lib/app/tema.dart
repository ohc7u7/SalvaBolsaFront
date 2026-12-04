import 'package:material_ui/material_ui.dart';

const verde = Color(0xff012d1d),
    crema = Color(0xfffbf9f4),
    arena = Color(0xfff2efe7),
    naranja = Color(0xffffb74d);
final tema = ThemeData(
  fontFamily: 'Work Sans',
  scaffoldBackgroundColor: crema,
  colorScheme: ColorScheme.fromSeed(seedColor: verde)
      .copyWith(primary: verde, surface: crema),
);

class Titulo extends StatelessWidget {
  const Titulo(this.texto, {this.tamano = 34, super.key});
  final String texto;
  final double tamano;
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      texto,
      style: TextStyle(
        fontFamily: 'Playfair Display',
        fontSize: tamano,
        height: 1.12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

import 'package:material_ui/material_ui.dart';

const verde = Color(0xff012d1d),
    crema = Color(0xfffbf9f4),
    arena = Color(0xfff2efe7),
    naranja = Color(0xffffb74d);
final tema = ThemeData(
  fontFamily: 'Work Sans',
  visualDensity: VisualDensity.standard,
  materialTapTargetSize: MaterialTapTargetSize.padded,
  textTheme: const TextTheme(
    bodyMedium: TextStyle(fontSize: 16, height: 1.6, color: Color(0xff1b1c19)),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      minimumSize: const Size(44, 44),
      textStyle: const TextStyle(
        fontFamily: 'Work Sans',
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(44, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(
        fontFamily: 'Work Sans',
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(44, 48),
      backgroundColor: naranja,
      foregroundColor: verde,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(
        fontFamily: 'Work Sans',
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
  scaffoldBackgroundColor: crema,
  colorScheme: ColorScheme.fromSeed(seedColor: verde)
      .copyWith(primary: verde, surface: crema),
);

class Titulo extends StatelessWidget {
  const Titulo(
    this.texto, {
    this.tamano = 40,
    this.nivel = 1,
    this.color = verde,
    super.key,
  });
  final String texto;
  final int nivel;
  final Color color;
  final double tamano;
  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    header: true,
    headingLevel: nivel,
    child: Text(
      texto,
      style: TextStyle(
        color: color,
        fontFamily: 'Playfair Display',
        fontSize: tamano,
        height: 1.12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

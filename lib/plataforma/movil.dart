import '../services/plataforma.dart';

/// Prepara la aplicación para Android e iOS antes de `runApp`: reemplaza
/// las piezas que en la web resuelve el navegador.
Future<void> configurarMovil() async {
  Plataforma.movil = true;
}

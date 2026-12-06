import 'rutas.dart';

/// Pantallas que visitó la persona en el teléfono, para que Atrás vuelva a
/// la anterior. go_router reemplaza la página en cada cambio, así que la
/// pila del Navigator no sirve para esto.
class HistorialMovil {
  final _pantallas = <String>[];

  /// Anota la pantalla que se está mostrando (dirección con sus filtros).
  void registrar(String ubicacion) {
    final ruta = Uri.parse(ubicacion).path;
    // Una pestaña raíz empieza un recorrido nuevo.
    if (raices.contains(ruta)) {
      _pantallas
        ..clear()
        ..add(ubicacion);
      return;
    }
    final ya = _pantallas.lastIndexWhere((p) => Uri.parse(p).path == ruta);
    if (ya >= 0) {
      // Volvió a una pantalla anterior: se olvida lo que quedó adelante.
      _pantallas
        ..removeRange(ya, _pantallas.length)
        ..add(ubicacion);
      return;
    }
    _pantallas.add(ubicacion);
  }

  /// La pantalla visitada antes de la actual, o null si se llegó directo.
  String? anterior() =>
      _pantallas.length >= 2 ? _pantallas[_pantallas.length - 2] : null;

  void limpiar() => _pantallas.clear();
}

/// Historial de la app en el teléfono.
final historial = HistorialMovil();

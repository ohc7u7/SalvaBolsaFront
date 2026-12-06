/// Credenciales de retiro guardadas para mostrarlas sin conexión (RNF-16).
/// En el teléfono se guardan cifradas; en la web y en las pruebas, en memoria.
abstract class AlmacenCredenciales {
  Future<void> guardar(String pedidoId, String json);
  Future<String?> leer(String pedidoId);

  /// Al cerrar sesión: no quedan credenciales de otra persona.
  Future<void> borrarTodo();
}

class CredencialesEnMemoria implements AlmacenCredenciales {
  final _guardadas = <String, String>{};

  @override
  Future<void> guardar(String pedidoId, String json) async =>
      _guardadas[pedidoId] = json;

  @override
  Future<String?> leer(String pedidoId) async => _guardadas[pedidoId];

  @override
  Future<void> borrarTodo() async => _guardadas.clear();
}

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../services/credenciales_guardadas.dart';

/// Credenciales de retiro cifradas en el teléfono (RNF-16). Un índice con los
/// pedidos guardados permite borrarlas todas al cerrar sesión.
class CredencialesSeguras implements AlmacenCredenciales {
  CredencialesSeguras(this._almacen);
  final FlutterSecureStorage _almacen;
  static const _indice = 'credenciales.indice';

  String _clave(String pedidoId) => 'credencial.$pedidoId';

  Future<Set<String>> _ids() async {
    final texto = await _almacen.read(key: _indice);
    if (texto == null) return {};
    return {for (final id in jsonDecode(texto) as List) id as String};
  }

  @override
  Future<void> guardar(String pedidoId, String json) async {
    await _almacen.write(key: _clave(pedidoId), value: json);
    final ids = await _ids()
      ..add(pedidoId);
    await _almacen.write(key: _indice, value: jsonEncode(ids.toList()));
  }

  @override
  Future<String?> leer(String pedidoId) => _almacen.read(key: _clave(pedidoId));

  @override
  Future<void> borrarTodo() async {
    for (final id in await _ids()) {
      await _almacen.delete(key: _clave(id));
    }
    await _almacen.delete(key: _indice);
  }
}

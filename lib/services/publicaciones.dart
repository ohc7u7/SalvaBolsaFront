import '../models/publicacion.dart';
import 'cliente.dart';

/// Publicaciones del comercio.
extension Publicaciones on Cliente {
  /// Copia los datos de una publicación anterior (#22). No publica nada.
  Future<BorradorSimilar> obtenerBorradorSimilar(String id) async =>
      BorradorSimilar.fromJson(
        await pedir(
          '/comercios/me/publicaciones/${Uri.encodeComponent(id)}/similar',
        ),
      );
}

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/tema.dart';
import '../../../models/plantilla.dart';
import '../../../widgets/iconos.dart';
import '../../../widgets/piezas.dart';

const productos = '/comercio/productos';
String rutaProducto(String id) => '$productos/${Uri.encodeComponent(id)}';

const _iconos = {
  'PANADERIA_PASTELERIA': Lucide.croissant,
  'FRUTAS_VERDURAS': Lucide.apple,
  'LACTEOS': Lucide.milk,
  'FIAMBRERIA': Lucide.ham,
  'ABARROTES': Lucide.shoppingBasket,
};

/// Cuadro verde con el icono de la categoría.
class IconoCategoria extends StatelessWidget {
  const IconoCategoria(this.categoria, {super.key, this.fondo = verdeSuave});
  final String categoria;
  final Color fondo;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(radio),
      ),
      child: Icon(_iconos[categoria] ?? Lucide.package, size: 24, color: verde),
    ),
  );
}

/// Etiquetas con los alérgenos.
class ListaAlergenos extends StatelessWidget {
  const ListaAlergenos(this.lista, {super.key});
  final List<String> lista;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Alérgenos',
    container: true,
    explicitChildNodes: true,
    child: Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final a in lista)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: arena,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(alergenos[a] ?? a, style: letra(tamano: 14)),
          ),
      ],
    ),
  );
}

/// El mismo mensaje sirve si el producto no existe o es de otro comercio.
class ProductoNoDisponible extends StatelessWidget {
  const ProductoNoDisponible({super.key});
  @override
  Widget build(BuildContext context) => MensajePagina(
    titulo: 'No encontramos este producto',
    detalle: 'Puede que la dirección esté mal.',
    icono: Lucide.searchX,
    children: [
      Boton('Ver mis productos', alPulsar: () => context.go(productos)),
    ],
  );
}

/// Respuestas que significan "no existe o no es tuyo".
bool esNoDisponible(int estado) => const [400, 403, 404].contains(estado);

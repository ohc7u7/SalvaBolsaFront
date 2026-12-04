import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/tema.dart';

class Inicio extends StatelessWidget {
  const Inicio({super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, medidas) {
      final ancho = medidas.maxWidth >= 740;
      final texto = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Temuco y Padre Las Casas'),
          const SizedBox(height: 16),
          Titulo(
            'Comida buena, a mitad de precio o menos.',
            tamano: ancho ? 62 : 42,
          ),
          const SizedBox(height: 18),
          const Text(
            'Los comercios de tu barrio arman bolsas sorpresa con lo que no alcanzaron a vender. Tú pagas menos y esa comida no se pierde.',
            style: TextStyle(fontSize: 19),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => context.go('/vecino/descubrir'),
            child: const Text('Descubrir bolsas'),
          ),
        ],
      );
      final imagen = Image.asset(
        'assets/imagenes/bolsa.png',
        height: ancho ? 400 : 236,
        excludeFromSemantics: true,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (ancho)
            Row(
              children: [
                Expanded(child: texto),
                Expanded(child: imagen),
              ],
            )
          else ...[
            texto,
            imagen,
          ],
          const SizedBox(height: 32),
          const Titulo('Así funciona'),
          const SizedBox(height: 16),
          _Grupo(
            ancho: ancho,
            datos: const [
              (
                'Elige una bolsa',
                'Mira las bolsas disponibles en comercios de tu comuna.',
              ),
              (
                'Resérvala y paga',
                'Tienes hasta 10 minutos para pagar. Luego recibes un QR y un código de 6 dígitos.',
              ),
              (
                'Retírala en el local',
                'Ve en el horario indicado y muestra tu código.',
              ),
            ],
          ),
          const SizedBox(height: 32),
          const Titulo('Antes de comprar'),
          const SizedBox(height: 16),
          _Grupo(
            ancho: ancho,
            datos: const [
              (
                'El contenido es sorpresa',
                'Antes de pagar verás el valor mínimo garantizado y los alérgenos.',
              ),
              (
                'La compra no se cancela',
                'Una vez pagada, no se puede anular.',
              ),
              (
                'Si no alcanzas a retirar',
                'Se te devuelve el 30 % de lo que pagaste.',
              ),
            ],
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(24),
            color: verde,
            child: DefaultTextStyle(
              style: const TextStyle(
                color: Colors.white,
                fontFamily: 'Work Sans',
                fontSize: 17,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Titulo('¿Tienes un comercio?'),
                  const SizedBox(height: 10),
                  const Text(
                    'Vende lo que te quedó del día, sin pagar comisión.',
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: naranja,
                      foregroundColor: verde,
                    ),
                    onPressed: () => context.go('/comercio/resumen'),
                    child: const Text('Ver portal del comercio'),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _Grupo extends StatelessWidget {
  const _Grupo({required this.ancho, required this.datos});
  final bool ancho;
  final List<(String, String)> datos;
  @override
  Widget build(BuildContext context) {
    final bloques = [
      for (final (titulo, detalle) in datos)
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Titulo(titulo, tamano: 23),
              const SizedBox(height: 6),
              Text(detalle),
            ],
          ),
        ),
    ];
    return ColoredBox(
      color: arena,
      child: ancho
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final bloque in bloques) Expanded(child: bloque)],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: bloques,
            ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/tema.dart';

class Inicio extends StatelessWidget {
  const Inicio({super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, medidas) {
      final ancho = MediaQuery.sizeOf(context).width > 800;
      Widget seccion(
        Widget child, {
        Color color = crema,
        double vertical = 0,
      }) => ColoredBox(
        color: color,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: vertical),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1184),
              child: SizedBox(width: double.infinity, child: child),
            ),
          ),
        ),
      );
      final tamano = (MediaQuery.sizeOf(context).width * .05).clamp(40.0, 64.0);
      final texto = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 18,
                color: Color(0xff7a4d00),
              ),
              Text(
                'Temuco y Padre Las Casas',
                style: TextStyle(
                  color: Color(0xff7a4d00),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: tamano * 7.5),
            child: Titulo(
              'Comida buena, a mitad de precio o menos.',
              tamano: tamano,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Los comercios de tu barrio arman bolsas sorpresa con lo que no alcanzaron a vender. Tú pagas menos y esa comida no se pierde.',
            style: TextStyle(fontSize: 19, color: Color(0xff55605a)),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => context.go('/vecino/descubrir'),
            child: const Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Descubrir bolsas'),
                Icon(Icons.arrow_forward, size: 20),
              ],
            ),
          ),
        ],
      );
      final imagen = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Image.asset(
            'assets/imagenes/bolsa.png',
            height: ancho ? 460 : null,
            excludeFromSemantics: true,
          ),
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          seccion(
            ancho
                ? Row(
                    children: [
                      Expanded(flex: 11, child: texto),
                      const SizedBox(width: 48),
                      Expanded(flex: 10, child: imagen),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [texto, const SizedBox(height: 48), imagen],
                  ),
            vertical: 56,
          ),
          seccion(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Titulo('Así funciona', nivel: 2, tamano: 32),
                const SizedBox(height: 16),
                _Grupo(
                  ancho: ancho,
                  pasos: true,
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
              ],
            ),
            color: arena,
            vertical: 64,
          ),
          seccion(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Titulo('Antes de comprar', nivel: 2, tamano: 32),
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
              ],
            ),
            vertical: 64,
          ),
          seccion(
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: verde,
                borderRadius: BorderRadius.circular(20),
              ),
              child: DefaultTextStyle(
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'Work Sans',
                  fontSize: 17,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Titulo(
                      '¿Tienes un comercio?',
                      nivel: 2,
                      tamano: 26,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Vende lo que te quedó del día, sin pagar comisión.',
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: verde,
                      ),
                      onPressed: () => context.go('/comercio/resumen'),
                      child: const Text('Ver portal del comercio'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 64),
        ],
      );
    },
  );
}

class _Grupo extends StatelessWidget {
  const _Grupo({required this.ancho, required this.datos, this.pasos = false});
  final bool pasos;
  final bool ancho;
  final List<(String, String)> datos;
  @override
  Widget build(BuildContext context) {
    final bloques = [
      for (final (i, (titulo, detalle)) in datos.indexed)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (pasos) ...[
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xff1b4332),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    [
                      Icons.shopping_bag_outlined,
                      Icons.qr_code,
                      Icons.location_on_outlined,
                    ][i],
                    color: naranja,
                  ),
                ),
                const SizedBox(height: 16),
                Titulo('${i + 1}. $titulo', tamano: 22, nivel: 3),
              ] else
                Text(
                  titulo,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              const SizedBox(height: 6),
              Text(detalle),
            ],
          ),
        ),
    ];
    return ColoredBox(
      color: pasos ? arena : crema,
      child: ancho && pasos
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

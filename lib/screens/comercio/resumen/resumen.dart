import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/tema.dart';
import '../../../models/finanzas.dart';
import '../../../services/cliente.dart';
import '../../../services/finanzas.dart';
import '../../../services/formato.dart';
import '../../../widgets/formulario.dart';
import '../../../widgets/iconos.dart';
import '../../../widgets/piezas.dart';
import '../piezas_dinero.dart';

/// "1 bolsa" o "3 bolsas".
String bolsas(int n) => n == 1 ? '1 bolsa' : '$n bolsas';

/// Semana del resumen: "30 nov al 6 dic".
String semana(ResumenSemanal r) =>
    '${diaMes(r.semanaInicio)} al ${diaMes(r.semanaFin)}';

/// Sin ventas ni liberaciones en la semana (RF-12 A1).
bool semanaVacia(ResumenSemanal r) =>
    r.ingresos == 0 &&
    r.vendidas == 0 &&
    r.retiradas == 0 &&
    r.noRetiradas == 0;

/// Resumen semanal del comercio (RF-12, P-11): ingresos liberados de lunes
/// a domingo y los retiros pendientes de hoy.
class PaginaResumen extends StatefulWidget {
  const PaginaResumen({super.key, required this.cliente});
  final Cliente cliente;
  @override
  State<PaginaResumen> createState() => _PaginaResumenState();
}

class _PaginaResumenState extends State<PaginaResumen> {
  ResumenSemanal? resumen;
  ErrorApi? error;
  bool cargando = true;
  Timer? reloj;

  @override
  void initState() {
    super.initState();
    cargar();
    // RNF-06: los retiros de hoy se actualizan cada 30 s.
    reloj = Timer.periodic(
      const Duration(seconds: 30),
      (_) => cargar(silencioso: true),
    );
  }

  Future<void> cargar({bool silencioso = false}) async {
    if (!silencioso) {
      setState(() {
        cargando = true;
        error = null;
      });
    }
    try {
      final datos = await widget.cliente.obtenerResumenSemanal();
      if (mounted) {
        setState(() {
          resumen = datos;
          error = null;
        });
      }
    } catch (fallo) {
      if (mounted && (!silencioso || resumen == null)) {
        setState(() => error = comoErrorApi(fallo));
      }
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  @override
  void dispose() {
    reloj?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = resumen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Titulo('Resumen semanal', tamano: tamanoTitulo(context)),
        Bajada(
          r == null
              ? 'Tus ventas de lunes a domingo y los retiros de hoy.'
              : 'Semana del ${semana(r)}. Se actualiza cada 30 segundos '
                    'mientras tienes esta página abierta.',
        ),
        const SizedBox(height: 24),
        Acciones(
          children: [
            Boton(
              'Crear una bolsa',
              icono: Lucide.plus,
              alPulsar: () => context.go('/comercio/bolsas/nueva'),
            ),
            Boton(
              'Ver bolsas',
              icono: Lucide.shoppingBag,
              variante: Variante.claro,
              alPulsar: () => context.go('/comercio/bolsas'),
            ),
            Boton(
              'Productos guardados',
              icono: Lucide.package,
              variante: Variante.claro,
              alPulsar: () => context.go('/comercio/productos'),
            ),
          ],
        ),
        const SizedBox(height: 32),
        EstadoCarga(
          cargando: cargando && r == null,
          error: error,
          reintentar: cargar,
          child: r == null ? const SizedBox.shrink() : _contenido(r),
        ),
      ],
    );
  }

  Widget _contenido(ResumenSemanal r) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (semanaVacia(r)) ...[
        Semantics(
          liveRegion: true,
          child: Text(
            'Esta semana aún no tienes ventas. Publica una bolsa para '
            'empezar.',
            style: letra(color: textoSuave, alto: 1.6),
          ),
        ),
        const SizedBox(height: 20),
      ],
      CuadriculaCifras([
        Cifra(
          'Ingresos de la semana',
          pesos(r.ingresos),
          'Liberados a tu saldo: retiros al 100 % y no retiros al 70 %.',
          oscura: true,
        ),
        Cifra('Bolsas vendidas', '${r.vendidas}', 'Pagadas esta semana.'),
        Cifra('Retiradas', '${r.retiradas}', 'Entregadas en tu local.'),
        Cifra(
          'No retiradas',
          '${r.noRetiradas}',
          'El vecino no llegó antes del límite.',
        ),
      ]),
      const SizedBox(height: 32),
      TarjetaSeccion(
        titulo: 'De dónde vienen tus ingresos',
        children: [
          Dato('Retiros validados', [
            '${r.retiros} · ${pesos(r.montoRetiros)} liberados',
          ]),
          Dato('No retiros compensados', [
            '${r.compensaciones} · 70 % de '
                '${pesos(r.montoPedidosNoRetirados)} = '
                '${pesos(r.montoCompensaciones)}',
          ]),
        ],
      ),
      const SizedBox(height: 40),
      Titulo('Retiros pendientes de hoy', tamano: 24, nivel: 2),
      const SizedBox(height: 8),
      Text(
        'Pedidos pagados que se retiran hoy, por hora de inicio.',
        style: letra(color: textoSuave, alto: 1.6),
      ),
      const SizedBox(height: 20),
      if (r.pendientesHoy.isEmpty)
        Text(
          'No tienes retiros pendientes hoy.',
          style: letra(color: textoSuave, alto: 1.6),
        )
      else
        for (final p in r.pendientesHoy) ...[
          _FilaPendiente(p),
          const SizedBox(height: 12),
        ],
    ],
  );
}

class _FilaPendiente extends StatelessWidget {
  const _FilaPendiente(this.p);
  final PedidoPendiente p;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    constraints: const BoxConstraints(maxWidth: 780),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: borde),
      borderRadius: BorderRadius.circular(radio),
    ),
    child: Wrap(
      spacing: 20,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${hora(p.ventana.inicio)}–${hora(p.ventana.fin)} · '
                'límite ${hora(p.ventana.limiteRetiro)}',
                style: letra(tamano: 18, peso: 650, color: verdeOscuro),
              ),
              const SizedBox(height: 4),
              Text(
                '${p.vecinoNombre} · ${bolsas(p.cantidadBolsas)} · '
                '${pesos(p.total)}',
                style: letra(alto: 1.5),
              ),
              Text(
                'Pedido ${p.numeroPedido}',
                style: letra(tamano: 15, color: textoSuave, alto: 1.5),
              ),
            ],
          ),
        ),
        Boton(
          'Validar retiro',
          etiqueta: 'Validar retiro del pedido ${p.numeroPedido}',
          icono: Lucide.qrCode,
          variante: Variante.claro,
          alPulsar: () => context.go('/comercio/validar'),
        ),
      ],
    ),
  );
}

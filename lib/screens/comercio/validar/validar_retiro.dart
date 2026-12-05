import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/tema.dart';
import '../../../models/retiro.dart';
import '../../../services/cliente.dart';
import '../../../services/formato.dart';
import '../../../services/idempotencia.dart';
import '../../../services/retiros.dart';
import '../../../widgets/formulario.dart';
import '../../../widgets/iconos.dart';
import '../../../widgets/piezas.dart';
import '../piezas_dinero.dart';
import 'reglas_validar.dart';

/// Validar retiro (RF-13, P-18 y P-19): el comercio escribe el código de
/// respaldo de la credencial, revisa el pedido y confirma la entrega.
class PaginaValidar extends StatefulWidget {
  const PaginaValidar({super.key, required this.cliente});
  final Cliente cliente;
  @override
  State<PaginaValidar> createState() => _PaginaValidarState();
}

class _PaginaValidarState extends State<PaginaValidar> {
  final codigo = TextEditingController();
  final focoCodigo = FocusNode(), focoResultado = FocusNode();
  bool intento = false, verificando = false, confirmando = false;
  String? errorCodigo, errorConfirmar;
  VerificacionRetiro? verificacion;
  EntregaConfirmada? entrega;

  /// Una clave por verificación: un reintento de la misma confirmación no
  /// libera los fondos dos veces.
  String? clave;

  Future<void> verificar() async {
    if (verificando) return;
    final error = revisarCodigo(codigo.text);
    setState(() {
      intento = true;
      errorCodigo = error;
    });
    if (error != null) return enfocarError(focoCodigo);
    setState(() => verificando = true);
    try {
      final datos = await widget.cliente.verificarCodigoRespaldo(
        codigo.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        verificacion = datos;
        clave = claveIdempotencia();
        errorConfirmar = null;
      });
      _enfocarResultado();
    } catch (fallo) {
      if (!mounted) return;
      setState(() => errorCodigo = mensajeValidacion(comoErrorApi(fallo)));
      enfocarError(focoCodigo);
    } finally {
      if (mounted) setState(() => verificando = false);
    }
  }

  Future<void> confirmar() async {
    final v = verificacion;
    if (confirmando || v == null) return;
    setState(() {
      confirmando = true;
      errorConfirmar = null;
    });
    try {
      final datos = await widget.cliente.confirmarEntrega(
        v.validacionId,
        clave!,
      );
      if (!mounted) return;
      setState(() => entrega = datos);
      _enfocarResultado();
    } catch (fallo) {
      if (mounted) {
        setState(() => errorConfirmar = mensajeValidacion(comoErrorApi(fallo)));
      }
    } finally {
      if (mounted) setState(() => confirmando = false);
    }
  }

  /// Vuelve al campo vacío para validar otro retiro.
  void otro() {
    setState(() {
      verificacion = null;
      entrega = null;
      clave = errorCodigo = errorConfirmar = null;
      intento = false;
    });
    codigo.clear();
    enfocarError(focoCodigo);
  }

  void _enfocarResultado() => WidgetsBinding.instance
    ..addPostFrameCallback((_) {
      if (focoResultado.context?.mounted ?? false) focoResultado.requestFocus();
    })
    ..scheduleFrame();

  @override
  void dispose() {
    codigo.dispose();
    focoCodigo.dispose();
    focoResultado.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = verificacion, e = entrega;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Titulo('Validar retiro', tamano: tamanoTitulo(context)),
        Bajada(
          e != null
              ? 'La entrega quedó registrada.'
              : v == null
              ? 'Pide al vecino su credencial de retiro y escribe el código '
                    'de respaldo de 6 dígitos que aparece bajo el código QR.'
              : 'Revisa el pedido con el vecino antes de entregar.',
        ),
        const SizedBox(height: 32),
        Focus(
          focusNode: focoResultado,
          skipTraversal: true,
          child: e != null
              ? _entregada(e)
              : v != null
              ? _pedido(v)
              : _formulario(),
        ),
      ],
    );
  }

  Widget _formulario() => TarjetaSeccion(
    titulo: 'Código de respaldo',
    children: [
      Campo(
        nombre: 'Código de 6 dígitos',
        ayuda: 'Se necesita conexión para validar.',
        error: intento ? errorCodigo : null,
        child: CampoTexto(
          controlador: codigo,
          foco: focoCodigo,
          corto: true,
          teclado: TextInputType.number,
          invalido: intento && errorCodigo != null,
          pista: '482913',
          alEnviar: verificar,
          alCambiar: (_) {
            if (errorCodigo != null) setState(() => errorCodigo = null);
          },
        ),
      ),
      const SizedBox(height: 24),
      Boton(
        verificando ? 'Verificando…' : 'Verificar código',
        icono: Lucide.qrCode,
        alPulsar: verificando ? null : verificar,
      ),
    ],
  );

  Widget _pedido(VerificacionRetiro v) => TarjetaSeccion(
    titulo: 'Pedido ${v.numeroPedido}',
    children: [
      Dato('Vecino', [v.vecinoNombre]),
      Dato('Bolsas', [
        for (final i in v.items) '${i.nombre} · ${pesos(i.precioRemate)}',
      ]),
      Dato('Total pagado', [pesos(v.total)]),
      Dato('Ventana de retiro', [
        '${ventanaRetiro(v.inicio, v.fin)} · límite ${hora(v.limiteRetiro)}',
      ]),
      Text(
        'Entrega la bolsa y luego confirma antes de las '
        '${hora(v.expiraEn)}. Al confirmar, el monto pasa a tu saldo '
        'disponible.',
        style: letra(color: textoSuave, alto: 1.6),
      ),
      const SizedBox(height: 16),
      MensajeError(errorConfirmar),
      const SizedBox(height: 8),
      Acciones(
        children: [
          Boton(
            confirmando ? 'Confirmando…' : 'Confirmar entrega',
            icono: Lucide.check,
            alPulsar: confirmando ? null : confirmar,
          ),
          Boton(
            errorConfirmar == null ? 'Cancelar' : 'Ingresar otro código',
            variante: Variante.claro,
            alPulsar: confirmando ? null : otro,
          ),
        ],
      ),
    ],
  );

  Widget _entregada(EntregaConfirmada e) => TarjetaSeccion(
    titulo: 'Bolsa entregada',
    children: [
      Semantics(
        liveRegion: true,
        child: Text(
          'Pedido ${e.numeroPedido} retirado a las ${hora(e.retiradoEn)}. '
          'Se liberaron ${pesos(e.montoLiberado)} a tu saldo disponible.',
          style: letra(alto: 1.6),
        ),
      ),
      const SizedBox(height: 18),
      Dato('Saldo disponible', [pesos(e.saldoDisponible)]),
      Acciones(
        children: [
          Boton('Validar otro retiro', alPulsar: otro),
          Boton(
            'Ver saldo',
            variante: Variante.claro,
            alPulsar: () => context.go('/comercio/saldo'),
          ),
        ],
      ),
    ],
  );
}

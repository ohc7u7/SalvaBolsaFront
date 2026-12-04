import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/tema.dart';
import '../../../models/plantilla.dart';
import '../../../models/publicacion.dart';
import '../../../services/cliente.dart';
import '../../../services/formato.dart';
import '../../../services/plantillas.dart';
import '../../../services/publicaciones.dart';
import '../../../widgets/formulario.dart';
import '../../../widgets/iconos.dart';
import '../../../widgets/piezas.dart';
import '../productos/piezas_producto.dart' show esNoDisponible;
import 'validacion.dart';

/// Paso 1 de una publicación, con los datos copiados de otra (#22, RF-10).
/// Aquí todavía no se publica.
class PaginaSimilar extends StatefulWidget {
  const PaginaSimilar({
    super.key,
    required this.cliente,
    required this.id,
    this.reloj = DateTime.now,
  });
  final Cliente cliente;
  final String id;
  final DateTime Function() reloj;
  @override
  State<PaginaSimilar> createState() => _PaginaSimilarState();
}

class _PaginaSimilarState extends State<PaginaSimilar> {
  final cantidad = TextEditingController(),
      valor = TextEditingController(),
      precio = TextEditingController(),
      inicio = TextEditingController(),
      fin = TextEditingController();
  late final _textos = {
    'cantidad': cantidad,
    'valorMinimo': valor,
    'precio': precio,
    'inicio': inicio,
    'fin': fin,
  };
  final focos = {for (final campo in camposPublicacion) campo: FocusNode()};
  final formulario = FormularioPublicacion();
  BorradorSimilar? similar;
  List<Plantilla> activas = const [];
  ErrorApi? error;
  bool cargando = true, revisado = false, correcto = false;

  /// Momento de la última revisión: un horario válido puede vencer mientras
  /// se edita.
  late DateTime ahora = widget.reloj();

  @override
  void initState() {
    super.initState();
    for (final c in _textos.values) {
      c.addListener(_copiar);
    }
    cargar();
  }

  void _copiar() => setState(() {
    formulario
      ..cantidad = cantidad.text
      ..valorMinimo = valor.text
      ..precio = precio.text
      ..inicio = inicio.text
      ..fin = fin.text;
    correcto = false;
  });

  Future<void> cargar() async {
    setState(() {
      cargando = true;
      error = null;
    });
    try {
      final datos = await Future.wait<Object>([
        widget.cliente.obtenerBorradorSimilar(widget.id),
        widget.cliente.listarPlantillas(incluirArchivadas: false),
      ]);
      if (!mounted) return;
      final s = datos[0] as BorradorSimilar;
      final p = datos[1] as List<Plantilla>;
      final f = FormularioPublicacion.de(s, p.map((p) => p.plantillaId));
      ahora = widget.reloj();
      similar = s;
      activas = p;
      formulario.plantillaId = f.plantillaId;
      cantidad.text = f.cantidad;
      valor.text = f.valorMinimo;
      precio.text = f.precio;
      inicio.text = f.inicio;
      fin.text = f.fin;
      correcto = false;
    } catch (fallo) {
      if (mounted) setState(() => error = comoErrorApi(fallo));
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  void revisar() {
    final errores = validarPublicacion(formulario, ahora = widget.reloj());
    setState(() {
      revisado = true;
      correcto = errores.isEmpty;
    });
    if (errores.isEmpty) return;
    // Lleva al primer campo con error.
    enfocarError(focos[camposPublicacion.firstWhere(errores.containsKey)]!);
  }

  @override
  void dispose() {
    for (final c in _textos.values) {
      c.dispose();
    }
    for (final f in focos.values) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (error != null && esNoDisponible(error!.estado)) {
      return MensajePagina(
        titulo: 'No encontramos esta publicación',
        detalle: 'Puede que la dirección esté mal.',
        icono: Lucide.searchX,
        children: [Boton('Ver mis bolsas', alPulsar: () => context.go(bolsas))],
      );
    }
    final s = similar;
    return EstadoCarga(
      cargando: cargando,
      error: error,
      reintentar: cargar,
      child: s == null ? const SizedBox.shrink() : _pagina(context, s),
    );
  }

  Widget _pagina(BuildContext context, BorradorSimilar s) {
    final todos = validarPublicacion(formulario, ahora);
    // Antes de revisar solo se avisa lo que no se pudo copiar.
    final errores = revisado
        ? todos
        : {
            'plantillaId': ?todos['plantillaId'],
            if (!s.horarioValido) 'fin': ?todos['fin'],
          };
    final calculo = resumenPublicacion(formulario);
    final original = activas.any(
      (p) => p.plantillaId == s.borrador.plantillaId,
    );

    Widget texto(
      String campo,
      String nombre, {
      String? ayuda,
      bool corto = false,
      String? pista,
    }) => Campo(
      nombre: nombre,
      ayuda: ayuda,
      error: errores[campo],
      child: CampoTexto(
        controlador: _textos[campo]!,
        foco: focos[campo],
        corto: corto,
        pista: pista,
        teclado: pista == null ? TextInputType.number : TextInputType.datetime,
        invalido: errores.containsKey(campo),
        alEnviar: revisar,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Volver('Bolsas', bolsas),
        Text('1 DE 2', style: letra(color: cafe, peso: 650, alto: 1.6)),
        Titulo('Crear una bolsa similar', tamano: tamanoTitulo(context)),
        const Bajada(
          'Copiamos los datos de tu publicación anterior para hoy. '
          'Revísalos y cambia lo que necesites.',
        ),
        Formulario(
          children: [
            Campo(
              nombre: 'Producto guardado',
              ayuda: original
                  ? null
                  : 'El producto original ya no está disponible.',
              error: errores['plantillaId'],
              child: CampoLista<String>(
                valor: formulario.plantillaId.isEmpty
                    ? null
                    : formulario.plantillaId,
                pista: 'Elige un producto',
                corto: false,
                foco: focos['plantillaId'],
                invalido: errores.containsKey('plantillaId'),
                opciones: {for (final p in activas) p.plantillaId: p.nombre},
                alCambiar: (v) => setState(() {
                  formulario.plantillaId = v;
                  correcto = false;
                }),
              ),
            ),
            texto('cantidad', 'Cantidad de bolsas', corto: true),
            _Pares(
              children: [
                texto(
                  'valorMinimo',
                  'Valor mínimo por bolsa',
                  ayuda: 'Lo que vale su contenido a precio normal, en pesos.',
                ),
                texto(
                  'precio',
                  'Precio por bolsa',
                  ayuda: 'Como máximo, la mitad del valor mínimo.',
                ),
                texto('inicio', 'Inicio del retiro, hoy', pista: '--:--'),
                texto('fin', 'Fin del retiro, hoy', pista: '--:--'),
              ],
            ),
            if (calculo != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: verdeSuave,
                  borderRadius: BorderRadius.circular(radio),
                ),
                child: Wrap(
                  spacing: 48,
                  runSpacing: 16,
                  children: [
                    _Cifra('Descuento', '${calculo.descuento} %'),
                    _Cifra('Total si se retiran todas', pesos(calculo.total)),
                  ],
                ),
              ),
            Semantics(
              liveRegion: true,
              child: !correcto
                  ? const SizedBox(width: double.infinity)
                  : Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: verde),
                        borderRadius: BorderRadius.circular(radio),
                      ),
                      child: Text(
                        'No encontramos errores en estos datos. Todavía no se '
                        'puede publicar desde aquí: estamos preparando el '
                        'paso 2.',
                        style: letra(alto: 1.6),
                      ),
                    ),
            ),
            Acciones(
              children: [
                Boton('Revisar publicación', alPulsar: revisar),
                Boton(
                  'Cancelar',
                  variante: Variante.claro,
                  alPulsar: () => context.go(bolsas),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// Campos de dos en dos; en pantallas angostas, uno bajo otro.
class _Pares extends StatelessWidget {
  const _Pares({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, medidas) {
      const minimo = 240.0, espacio = 24.0;
      final columnas = ((medidas.maxWidth + espacio) / (minimo + espacio))
          .floor()
          .clamp(1, children.length);
      final ancho = (medidas.maxWidth - espacio * (columnas - 1)) / columnas;
      return Wrap(
        spacing: espacio,
        runSpacing: 28,
        children: [
          for (final hijo in children) SizedBox(width: ancho, child: hijo),
        ],
      );
    },
  );
}

/// Nombre y cifra del cálculo, leídos juntos.
class _Cifra extends StatelessWidget {
  const _Cifra(this.nombre, this.valor);
  final String nombre, valor;
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(nombre, style: letra(alto: 1.6)),
        Text(
          valor,
          style: letra(tamano: 22, peso: 650, color: verdeOscuro, alto: 1.6),
        ),
      ],
    ),
  );
}

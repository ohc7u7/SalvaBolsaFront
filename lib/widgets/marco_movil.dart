part of 'marco.dart';

/// Carcasa de la app en el teléfono: barra superior con el título y la
/// flecha atrás, contenido sin el pie de la web y barra inferior por rol.
extension _Movil on _MarcoState {
  Widget _movil(BuildContext context, Widget cuerpo, String titulo) {
    final ruta = widget.ruta;
    final vecino = ruta.startsWith('/vecino/');
    final padre = rutaPadre(widget.ubicacion);
    final inicio = ruta == '/';
    final sesion = widget.cliente.sesion;
    final zona = ruta == descubrir && sesion.rol == 'VECINO'
        ? Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: _Zona(
              key: ValueKey(sesion.token),
              perfil: widget.perfil,
              maximo: MediaQuery.sizeOf(context).width - 40,
            ),
          )
        : null;
    final contenido = inicio
        ? cuerpo
        : CustomScrollView(
            key: ValueKey(ruta),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                sliver: SliverToBoxAdapter(
                  child: TituloPantalla(
                    texto: titulo,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [?zona, cuerpo],
                    ),
                  ),
                ),
              ),
            ],
          );
    // PopScope, y no BackButtonListener: con el Atrás predictivo de Android
    // el sistema solo entrega el gesto a la app si una ruta lo reclama.
    return PopScope(
      canPop: padre == null,
      onPopInvokedWithResult: (salio, _) {
        if (!salio && padre != null) context.go(padre);
      },
      child: Title(
        title: '$titulo · SalvaBolsa',
        color: verdeOscuro,
        child: Scaffold(
          backgroundColor: crema,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                if (!inicio) _barraSuperior(context, titulo, padre, vecino),
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(child: contenido),
                      _salto(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: vecino && sesion.rol == 'VECINO'
              ? _barraInferior(context)
              : null,
        ),
      ),
    );
  }

  Widget _barraSuperior(
    BuildContext context,
    String titulo,
    String? padre,
    bool vecino,
  ) => Container(
    height: 60,
    padding: const EdgeInsets.symmetric(horizontal: 6),
    decoration: const BoxDecoration(
      color: crema,
      border: Border(bottom: BorderSide(color: borde)),
    ),
    child: Row(
      children: [
        if (padre != null)
          IconButton(
            tooltip: 'Atrás',
            iconSize: 22,
            color: verdeOscuro,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: () => context.go(padre),
            icon: const Icon(Lucide.arrowLeft),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Image.asset(
              'assets/imagenes/marca.png',
              width: 28,
              height: 28,
              excludeFromSemantics: true,
            ),
          ),
        const SizedBox(width: 4),
        Expanded(
          child: Semantics(
            header: true,
            headingLevel: 1,
            child: Text(
              titulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: letra(
                titulo: true,
                tamano: 21,
                peso: 700,
                alto: 1.2,
                color: verdeOscuro,
              ),
            ),
          ),
        ),
        if (vecino && widget.cliente.sesion.rol == 'VECINO')
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 6),
            child: _carrito()!.first,
          ),
      ],
    ),
  );
}

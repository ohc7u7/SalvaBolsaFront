import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../services/cliente.dart';
import '../app/rutas.dart';
import '../app/tema.dart';

const vecinos = [
  ('Descubre', descubrir, Icons.explore_outlined),
  ('Mis rescates', '/vecino/rescates', Icons.shopping_bag_outlined),
  ('Perfil', '/vecino/perfil', Icons.person_outline),
];
const comercios = [
  ('Resumen', resumen, Icons.dashboard_outlined),
  ('Productos', '/comercio/productos', Icons.inventory_2_outlined),
  ('Bolsas', '/comercio/bolsas', Icons.shopping_bag_outlined),
  ('Saldo', '/comercio/saldo', Icons.account_balance_wallet_outlined),
  ('Perfil del local', '/comercio/local', Icons.store_outlined),
  ('Ayuda', '/comercio/ayuda', Icons.help_outline),
];

class Marco extends StatefulWidget {
  const Marco({
    super.key,
    required this.ruta,
    required this.visitas,
    required this.ubicacion,
    required this.cliente,
    required this.child,
  });
  final String ruta, ubicacion;
  final ValueListenable<int> visitas;
  final Cliente cliente;
  final Widget child;
  @override
  State<Marco> createState() => _MarcoState();
}

class _MarcoState extends State<Marco> {
  final contenido = FocusNode(
    debugLabel: 'Contenido principal',
    skipTraversal: true,
  );
  @override
  void initState() {
    super.initState();
    widget.visitas.addListener(enfocarPagina);
    if (widget.visitas.value > 0) enfocarPagina();
  }

  @override
  void didUpdateWidget(Marco anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.ubicacion != widget.ubicacion) enfocarPagina();
  }

  void enfocarPagina() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ModalRoute.isCurrentOf(context) == true) {
        contenido.requestFocus();
      }
    });
  }

  bool mostrarSalto = false;
  @override
  void dispose() {
    widget.visitas.removeListener(enfocarPagina);
    contenido.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ruta = widget.ruta, cliente = widget.cliente;
    final ancho = MediaQuery.sizeOf(context).width;
    final vecino = ruta.startsWith('/vecino/'),
        comercio = ruta.startsWith('/comercio/');
    final lateral = comercio && ancho > 800, inferior = vecino && ancho <= 600;
    final sesion = cliente.sesion;
    final marca = TextButton.icon(
      style: TextButton.styleFrom(padding: EdgeInsets.zero),
      onPressed: () => context.go('/'),
      icon: Image.asset(
        'assets/imagenes/marca.png',
        width: 36,
        height: 36,
        excludeFromSemantics: true,
      ),
      label: const Text(
        'SalvaBolsa',
        style: TextStyle(
          fontFamily: 'Playfair Display',
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    final acceso = OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        side: const BorderSide(color: Color(0xffd5d8d1)),
      ),
      icon: Icon(sesion.token == null ? Icons.login : Icons.logout, size: 18),
      onPressed: () {
        if (sesion.token == null) {
          context.go('/entrar');
        } else {
          sesion.cerrar();
          context.go('/');
        }
      },
      label: Text(sesion.token == null ? 'Entrar' : 'Salir'),
    );
    Widget enlace((String, String, IconData) item) {
      final activo = ruta == item.$2 || ruta.startsWith('${item.$2}/');
      final estilo = TextButton.styleFrom(
        alignment: comercio ? Alignment.centerLeft : Alignment.center,
        backgroundColor: activo && comercio ? verde : null,
        foregroundColor: activo && comercio ? Colors.white : verde,
        padding: EdgeInsets.symmetric(
          horizontal: inferior ? 4 : 12,
          vertical: 6,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(comercio ? 12 : 0),
        ),
        textStyle: TextStyle(
          fontFamily: 'Work Sans',
          fontSize: inferior ? 15 : 16,
          fontWeight: activo ? FontWeight.w700 : FontWeight.w500,
        ),
      );
      final boton = TextButton(
        style: estilo,
        onPressed: () => context.go(item.$2),
        child: inferior
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(item.$3, size: 20),
                  Text(item.$1, textAlign: TextAlign.center),
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(item.$3, size: 20),
                  const SizedBox(width: 8),
                  Flexible(child: Text(item.$1)),
                ],
              ),
      );
      return Semantics(
        selected: activo,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                width: 3,
                color: activo && vecino ? naranja : Colors.transparent,
              ),
            ),
          ),
          child: boton,
        ),
      );
    }

    final qr = FilledButton.icon(
      onPressed: () => context.go('/comercio/validar'),
      icon: const Icon(Icons.qr_code),
      label: const Text('Validar QR'),
    );
    final salto = SizedBox(
      width: mostrarSalto ? null : 1,
      height: mostrarSalto ? null : 1,
      child: Opacity(
        opacity: mostrarSalto ? 1 : 0,
        child: TextButton(
          onFocusChange: (activo) => setState(() => mostrarSalto = activo),
          onPressed: () {
            contenido.requestFocus();
            final destino = contenido.context;
            if (destino != null) Scrollable.ensureVisible(destino);
          },
          child: const Text('Saltar al contenido'),
        ),
      ),
    );
    final opciones = <Widget>[
      if (vecino) ...[
        if (!inferior)
          for (final item in vecinos) enlace(item),
        if (sesion.rol == 'VECINO')
          _Zona(key: ValueKey(sesion.token), cliente: cliente),
      ] else ...[
        TextButton(
          onPressed: () => context.go(descubrir),
          child: const Text('Para vecinos'),
        ),
        TextButton(
          onPressed: () => context.go(resumen),
          child: const Text('Para comercios'),
        ),
      ],
    ];
    final marcaComercio = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        marca,
        const Padding(
          padding: EdgeInsets.only(left: 46),
          child: Text('Portal del comercio', style: TextStyle(fontSize: 14)),
        ),
      ],
    );
    final listaComercio = [
      for (final item in comercios) enlace(item),
      Align(alignment: Alignment.centerLeft, child: acceso),
    ];
    final compacta =
        ancho <= 900 || MediaQuery.textScalerOf(context).scale(16) > 20;
    final cabecera = ColoredBox(
      color: comercio ? arena : crema,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: comercio ? 20 : 24,
          vertical: comercio ? 24 : 8,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1184),
            child: comercio
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      salto,
                      marcaComercio,
                      const SizedBox(height: 20),
                      Wrap(
                        runSpacing: 6,
                        spacing: 6,
                        children: [
                          for (final item in comercios)
                            SizedBox(
                              width: (ancho - 46) / 2,
                              child: enlace(item),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Align(alignment: Alignment.centerLeft, child: acceso),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      salto,
                      OverflowBar(
                        alignment: MainAxisAlignment.spaceBetween,
                        overflowAlignment: OverflowBarAlignment.end,
                        children: [
                          marca,
                          if (!compacta)
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [...opciones, acceso],
                            )
                          else
                            acceso,
                        ],
                      ),
                      if (compacta && opciones.isNotEmpty)
                        Wrap(children: opciones),
                    ],
                  ),
          ),
        ),
      ),
    );
    final lateralComercio = ColoredBox(
      color: arena,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            salto,
            marcaComercio,
            const SizedBox(height: 16),
            qr,
            const SizedBox(height: 16),
            Expanded(child: ListView(children: listaComercio)),
          ],
        ),
      ),
    );
    final cuerpo = CustomScrollView(
      key: ValueKey(ruta),
      slivers: [
        if (!lateral) SliverToBoxAdapter(child: cabecera),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: ruta == '/' ? double.infinity : 1232,
              ),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: ruta == '/'
                      ? 0
                      : comercio && lateral
                      ? 40
                      : 24,
                  vertical: ruta == '/' ? 0 : 40,
                ),
                child: Focus(
                  focusNode: contenido,
                  child: Semantics(
                    container: true,
                    explicitChildNodes: true,
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (!comercio)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                color: arena,
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 20,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('SalvaBolsa · Temuco y Padre Las Casas'),
                    TextButton(
                      onPressed: () => context.go('/ayuda'),
                      child: const Text('Ayuda'),
                    ),
                    if (kDebugMode) _Conexion(cliente: cliente),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
    final titulo = ruta == '/'
        ? 'Rescata comida de tu barrio'
        : paginas[ruta] ?? 'Página no encontrada';
    return Title(
      title: '$titulo · SalvaBolsa',
      color: verde,
      child: Scaffold(
        body: SafeArea(
          child: lateral
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: 264, child: lateralComercio),
                    Expanded(child: cuerpo),
                  ],
                )
              : cuerpo,
        ),
        bottomNavigationBar: inferior
            ? SafeArea(
                child: Wrap(
                  alignment: WrapAlignment.spaceAround,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final item in vecinos)
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: ancho / 3,
                          minHeight: 72,
                        ),
                        child: enlace(item),
                      ),
                  ],
                ),
              )
            : comercio && !lateral
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: qr,
                ),
              )
            : null,
      ),
    );
  }
}

class _Conexion extends StatefulWidget {
  const _Conexion({required this.cliente});
  final Cliente cliente;
  @override
  State<_Conexion> createState() => _ConexionState();
}

class _ConexionState extends State<_Conexion> {
  late final estado =
      Cliente(
            widget.cliente.sesion,
            widget.cliente.httpCliente,
            direccion: Uri.parse(widget.cliente.base).origin,
          )
          .pedir('/openapi.json', autenticado: false)
          .then(
            (_) => 'Backend conectado',
            onError: (_) => 'Backend sin conexión',
          );
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: estado,
    builder: (_, s) => Semantics(
      liveRegion: true,
      child: Text(s.data ?? 'Comprobando el backend…'),
    ),
  );
}

class _Zona extends StatefulWidget {
  const _Zona({super.key, required this.cliente});
  final Cliente cliente;
  @override
  State<_Zona> createState() => _ZonaState();
}

class _ZonaState extends State<_Zona> {
  late final perfil = widget.cliente.pedir('/vecinos/me');
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: perfil,
    builder: (_, s) {
      if (s.hasError) {
        return const Text('No se pudo cargar la zona de búsqueda.');
      }
      if (s.data is! Map) return const SizedBox.shrink();
      final p = s.data as Map;
      final comuna = const {
        'TEMUCO': 'Temuco',
        'PADRE_LAS_CASAS': 'Padre Las Casas',
      }[p['comuna']];
      final texto = [
        p['barrio'],
        comuna,
      ].whereType<String>().where((s) => s.trim().isNotEmpty).join(', ');
      return Text(texto, semanticsLabel: 'Zona de búsqueda: $texto');
    },
  );
}

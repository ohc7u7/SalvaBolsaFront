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
    required this.cliente,
    required this.child,
  });
  final String ruta;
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
  bool mostrarSalto = false;
  @override
  void dispose() {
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
      onPressed: () => context.go('/'),
      icon: Image.asset(
        'assets/imagenes/marca.png',
        width: 32,
        height: 32,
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
    final acceso = TextButton(
      onPressed: () {
        if (sesion.token == null) {
          context.go('/entrar');
        } else {
          sesion.cerrar();
          context.go('/');
        }
      },
      child: Text(sesion.token == null ? 'Entrar' : 'Salir'),
    );
    Widget enlace((String, String, IconData) item) => Semantics(
      selected: ruta == item.$2 || ruta.startsWith('${item.$2}/'),
      child: TextButton.icon(
        onPressed: () => context.go(item.$2),
        icon: Icon(item.$3, size: 19),
        label: Text(item.$1),
      ),
    );
    final qr = FilledButton.icon(
      onPressed: () => context.go('/comercio/validar'),
      icon: const Icon(Icons.qr_code),
      label: const Text('Validar QR'),
    );
    final cabecera = ColoredBox(
      color: comercio ? arena : Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: mostrarSalto ? null : 1,
              height: mostrarSalto ? null : 1,
              child: Opacity(
                opacity: mostrarSalto ? 1 : 0,
                child: TextButton(
                  onFocusChange: (activo) =>
                      setState(() => mostrarSalto = activo),
                  onPressed: () {
                    contenido.requestFocus();
                    final destino = contenido.context;
                    if (destino != null) Scrollable.ensureVisible(destino);
                  },
                  child: const Text('Saltar al contenido'),
                ),
              ),
            ),
            marca,
            if (comercio) ...[
              const Text('Portal del comercio'),
              if (lateral) qr,
              for (final item in comercios)
                lateral
                    ? SizedBox(width: 210, child: enlace(item))
                    : SizedBox(width: (ancho - 48) / 2, child: enlace(item)),
            ] else if (vecino) ...[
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
            acceso,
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
              constraints: const BoxConstraints(maxWidth: 1184),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(ancho < 600 ? 20 : 40),
                child: Focus(focusNode: contenido, child: widget.child),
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
                    SizedBox(
                      width: 264,
                      child: ColoredBox(
                        color: arena,
                        child: SingleChildScrollView(child: cabecera),
                      ),
                    ),
                    Expanded(child: cuerpo),
                  ],
                )
              : cuerpo,
        ),
        bottomNavigationBar: inferior
            ? SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final item in vecinos) Flexible(child: enlace(item)),
                  ],
                ),
              )
            : comercio && !lateral
            ? SafeArea(
                child: Padding(padding: const EdgeInsets.all(8), child: qr),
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

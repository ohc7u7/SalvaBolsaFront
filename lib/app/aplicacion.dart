import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../services/cliente.dart';
import '../screens/comercio/bolsas/similar.dart';
import '../screens/comercio/productos/detalle.dart';
import '../screens/comercio/productos/formulario_producto.dart';
import '../screens/comercio/productos/lista.dart';
import '../screens/publico/inicio.dart';
import '../screens/vecino/perfil/editar_perfil.dart';
import '../screens/vecino/perfil/perfil.dart';
import '../services/perfil_vecino.dart';
import '../services/sesion/sesion.dart';
import '../widgets/formulario.dart';
import '../widgets/iconos.dart';
import '../widgets/marco.dart';
import '../widgets/piezas.dart';
import 'rutas.dart';
import 'tema.dart';

class Aplicacion extends StatefulWidget {
  const Aplicacion({
    super.key,
    this.inicial,
    this.transporte,
    this.reloj = DateTime.now,
  });
  final String? inicial;
  final http.Client? transporte;

  /// Hora actual; las pruebas la fijan.
  final DateTime Function() reloj;
  @override
  State<Aplicacion> createState() => _AplicacionState();
}

class _AplicacionState extends State<Aplicacion> {
  final sesion = Sesion();
  late final transporte = widget.transporte ?? http.Client();
  late final cliente = Cliente(sesion, transporte);
  late final perfil = PerfilVecino(cliente);
  final avisos = Avisos();
  final visitas = _Visitas();
  late final router = GoRouter(
    observers: [visitas],
    initialLocation: widget.inicial,
    refreshListenable: sesion,
    redirect: (context, state) {
      final ruta = state.matchedLocation;
      if (state.error != null) return null;
      if (ruta == '/entrar' && sesion.rol != null) {
        return despuesDeEntrar(
          state.uri.queryParameters['volver'],
          sesion.rol!,
        );
      }
      final requerido = rolNecesario(ruta);
      if (requerido == null || requerido == sesion.rol) return null;
      if (sesion.rol == null) {
        return Uri(
          path: '/entrar',
          queryParameters: {'volver': state.uri.toString()},
        ).toString();
      }
      return '/sin-permiso';
    },
    routes: [
      GoRoute(path: '/vecino', redirect: (_, _) => descubrir),
      GoRoute(path: '/comercio', redirect: (_, _) => resumen),
      for (final entrada in paginas.entries)
        GoRoute(
          path: entrada.key,
          // Cambio de página instantáneo, como en la web anterior: sin el
          // zoom de Material, que movía también el encabezado y el pie.
          pageBuilder: (context, state) => NoTransitionPage(
            key: state.pageKey,
            child: ListenableBuilder(
              listenable: sesion,
              builder: (_, _) => Marco(
                ruta: entrada.key,
                ubicacion: state.uri.path,
                visitas: visitas.cambios,
                cliente: cliente,
                perfil: perfil,
                avisos: avisos,
                child: _contenido(context, entrada.key, state),
              ),
            ),
          ),
        ),
    ],
    errorPageBuilder: (context, state) => NoTransitionPage(
      key: state.pageKey,
      child: Marco(
        ruta: '',
        ubicacion: state.uri.path,
        visitas: visitas.cambios,
        cliente: cliente,
        perfil: perfil,
        avisos: avisos,
        child: MensajePagina(
          titulo: 'No encontramos esta página',
          detalle: 'Revisa la dirección o vuelve al inicio.',
          icono: Lucide.searchX,
          children: [
            Boton('Volver al inicio', alPulsar: () => context.go('/')),
          ],
        ),
      ),
    ),
  );

  Widget _contenido(BuildContext context, String ruta, GoRouterState state) {
    if (ruta == '/') return const Inicio();
    final id = state.pathParameters['id'];
    switch (ruta) {
      case '/comercio/productos':
        return ListaProductos(cliente: cliente);
      case '/comercio/productos/nuevo':
        return FormularioProductoPagina(cliente: cliente, avisos: avisos);
      case '/comercio/productos/:id':
        return DetalleProducto(
          key: ValueKey(id),
          cliente: cliente,
          avisos: avisos,
          id: id!,
        );
      case '/comercio/productos/:id/editar':
        return FormularioProductoPagina(
          key: ValueKey(id),
          cliente: cliente,
          avisos: avisos,
          id: id,
        );
      case '/comercio/bolsas/:id/similar':
        return PaginaSimilar(
          key: ValueKey(id),
          cliente: cliente,
          id: id!,
          reloj: widget.reloj,
        );
      case rutaPerfil:
        return PaginaPerfil(perfil: perfil);
      case '/vecino/perfil/datos':
        return EditarDatos(perfil: perfil, avisos: avisos);
      case '/vecino/perfil/preferencias':
        return EditarPreferencias(perfil: perfil, avisos: avisos);
    }
    final titulo = paginas[ruta]!;
    if (ruta == '/sin-permiso') {
      return MensajePagina(
        titulo: titulo,
        detalle: 'Es para otro tipo de cuenta.',
        icono: Lucide.lock,
        children: [
          Boton(
            sesion.rol == null ? 'Ir al inicio' : 'Ir a mi página',
            alPulsar: () => context.go(inicioDe(sesion.rol)),
          ),
        ],
      );
    }
    if (ruta == '/entrar') {
      final cuentas = CuentaPrueba.cargar();
      return MensajePagina(
        titulo: titulo,
        detalle: state.uri.queryParameters['volver'] == null
            ? 'El inicio de sesión todavía no está disponible.'
            : 'Necesitas entrar con tu cuenta para ver esa página.',
        icono: Lucide.logIn,
        children: [
          // Solo en desarrollo: entra con un acceso de prueba, sin contraseña.
          if (kDebugMode)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Titulo(
                    'Cuentas de prueba',
                    tamano: 20,
                    nivel: 2,
                    alineacion: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  if (cuentas.isEmpty)
                    Text(
                      'No hay cuentas. Créalas con la herramienta local.',
                      textAlign: TextAlign.center,
                      style: letra(color: textoSuave, alto: 1.6),
                    ),
                  for (final cuenta in cuentas) ...[
                    Boton(
                      cuenta.nombre,
                      variante: Variante.claro,
                      ancho: true,
                      alPulsar: () => sesion.entrar(cuenta.token),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          if (sesion.vencida)
            Semantics(
              liveRegion: true,
              child: Text(
                'Este acceso ya venció. Crea otros con la herramienta local.',
                textAlign: TextAlign.center,
                style: letra(color: rojo, peso: 550),
              ),
            ),
        ],
      );
    }
    return MensajePagina(
      titulo: titulo,
      detalle: 'Estamos preparando esta sección.',
      icono: Lucide.hammer,
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: sesion,
    builder: (_, _) => MaterialApp.router(
      title: 'SalvaBolsa',
      theme: tema,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      locale: const Locale('es', 'CL'),
      supportedLocales: const [Locale('es', 'CL')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    ),
  );
  @override
  void dispose() {
    router.dispose();
    visitas.cambios.dispose();
    perfil.dispose();
    avisos.dispose();
    sesion.dispose();
    if (widget.transporte == null) transporte.close();
    super.dispose();
  }
}

class _Visitas extends NavigatorObserver {
  final cambios = ValueNotifier(0);
  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    if (previousTopRoute != null) cambios.value++;
  }
}

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../services/cliente.dart';
import '../screens/publico/inicio.dart';
import '../services/sesion/sesion.dart';
import '../widgets/marco.dart';
import 'rutas.dart';
import 'tema.dart';

class Aplicacion extends StatefulWidget {
  const Aplicacion({super.key, this.inicial, this.transporte});
  final String? inicial;
  final http.Client? transporte;
  @override
  State<Aplicacion> createState() => _AplicacionState();
}

class _AplicacionState extends State<Aplicacion> {
  final sesion = Sesion();
  late final transporte = widget.transporte ?? http.Client();
  late final cliente = Cliente(sesion, transporte);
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
          builder: (context, state) => ListenableBuilder(
            listenable: sesion,
            builder: (_, _) => Marco(
              ruta: entrada.key,
              ubicacion: state.uri.path,
              visitas: visitas.cambios,
              cliente: cliente,
              child: _contenido(context, entrada.key, state),
            ),
          ),
        ),
    ],
    errorBuilder: (context, state) => Marco(
      ruta: '',
      ubicacion: state.uri.path,
      visitas: visitas.cambios,
      cliente: cliente,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Titulo('No encontramos esta página'),
          const Text('Revisa la dirección o vuelve al inicio.'),
          TextButton(
            onPressed: () => context.go('/'),
            child: const Text('Volver al inicio'),
          ),
        ],
      ),
    ),
  );
  Widget _contenido(BuildContext context, String ruta, GoRouterState state) {
    if (ruta == '/') return const Inicio();
    final volver = state.uri.queryParameters['volver'];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: DefaultTextStyle.merge(
        textAlign: TextAlign.center,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: const Color(0xffdcefe3),
              child: Icon(
                ruta == '/entrar'
                    ? Icons.login
                    : ruta == '/sin-permiso'
                    ? Icons.lock_outline
                    : Icons.construction,
                size: 32,
                color: verde,
              ),
            ),
            const SizedBox(height: 16),
            Titulo(
              paginas[ruta]!,
              tamano: (MediaQuery.sizeOf(context).width * .04).clamp(32, 40),
            ),
            const SizedBox(height: 12),
            if (ruta == '/sin-permiso') ...[
              const Text('Es para otro tipo de cuenta.'),
              TextButton(
                onPressed: () => context.go(inicioDe(sesion.rol)),
                child: Text(
                  sesion.rol == null ? 'Ir al inicio' : 'Ir a mi página',
                ),
              ),
            ] else if (ruta == '/entrar') ...[
              Text(
                volver == null
                    ? 'El inicio de sesión todavía no está disponible.'
                    : 'Necesitas entrar con tu cuenta para ver esa página.',
              ),
              if (sesion.vencida)
                Semantics(
                  liveRegion: true,
                  child: const Text(
                    'Este acceso ya venció. Crea otros con la herramienta local.',
                  ),
                ),
              if (kDebugMode) ...[
                const SizedBox(height: 24),
                const Titulo('Cuentas de prueba', tamano: 24, nivel: 2),
                if (CuentaPrueba.cargar().isEmpty)
                  const Text(
                    'No hay cuentas. Créalas con la herramienta local.',
                  ),
                for (final cuenta in CuentaPrueba.cargar())
                  OutlinedButton(
                    onPressed: () {
                      sesion.entrar(cuenta.token);
                    },
                    child: Text(cuenta.nombre),
                  ),
              ],
            ] else
              const Text('Estamos preparando esta sección.'),
          ],
        ),
      ),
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

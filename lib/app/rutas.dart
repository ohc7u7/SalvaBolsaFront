const descubrir = '/vecino/descubrir', resumen = '/comercio/resumen';
const paginas = {
  '/': 'Inicio',
  '/entrar': 'Entrar',
  '/sin-permiso': 'No puedes ver esta página',
  '/ayuda': 'Ayuda',
  descubrir: 'Descubrir',
  '$descubrir/:id': 'Detalle de la bolsa',
  '/vecino/carrito': 'Carrito',
  '/vecino/carrito/:id/pago': 'Pagar el pedido',
  '/vecino/carrito/:id/resultado': 'Resultado del pago',
  '/vecino/rescates': 'Mis rescates',
  '/vecino/rescates/:id/credencial': 'Credencial de retiro',
  '/vecino/perfil': 'Perfil',
  '/vecino/perfil/datos': 'Editar datos personales',
  '/vecino/perfil/preferencias': 'Editar preferencias',
  resumen: 'Resumen semanal',
  '/comercio/productos': 'Productos guardados',
  '/comercio/productos/nuevo': 'Guardar producto',
  '/comercio/productos/:id': 'Producto guardado',
  '/comercio/productos/:id/editar': 'Editar producto',
  '/comercio/bolsas': 'Bolsas',
  '/comercio/bolsas/:id/similar': 'Crear una bolsa similar',
  '/comercio/saldo': 'Saldo y retiro de fondos',
  '/comercio/local': 'Perfil del local',
  '/comercio/validar': 'Validar retiro',
  '/comercio/ayuda': 'Ayuda',
};
String? rolNecesario(String ruta) {
  if (ruta.startsWith('/comercio/')) return 'COMERCIANTE';
  if (ruta.startsWith('/vecino/') &&
      ruta != descubrir &&
      !ruta.startsWith('$descubrir/')) {
    return 'VECINO';
  }
  return null;
}

String inicioDe(String? rol) => rol == 'COMERCIANTE'
    ? resumen
    : rol == 'VECINO'
    ? descubrir
    : '/';
String despuesDeEntrar(String? volver, String rol) {
  final uri = Uri.tryParse(volver ?? '');
  if (uri != null &&
      !uri.hasScheme &&
      !uri.hasAuthority &&
      !uri.path.contains('\\') &&
      rolNecesario(uri.path) == rol) {
    final valido = paginas.keys.any((ruta) {
      final patron = ruta
          .split('/')
          .map((s) => s.startsWith(':') ? '[^/]+' : RegExp.escape(s))
          .join('/');
      return RegExp('^$patron\$').hasMatch(uri.path);
    });
    if (valido) return uri.toString();
  }
  return inicioDe(rol);
}

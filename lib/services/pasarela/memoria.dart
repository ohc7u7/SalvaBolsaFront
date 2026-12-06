/// Fuera del navegador (pruebas): se anotan las salidas a la pasarela.
final salidas = <String>[];

/// Dirección a la que vuelve la pasarela. En el teléfono,
/// `configurarMovil()` la cambia por el esquema `salvabolsa://app`.
String Function() origen = () => 'http://localhost';

/// Abre la pasarela. En el teléfono, `configurarMovil()` abre el navegador.
void Function(String url) abrirPasarela = salidas.add;

/// Dirección base de la app, para que la pasarela sepa a dónde volver.
String origenWeb() => origen();

void irAPasarela(String url) => abrirPasarela(url);

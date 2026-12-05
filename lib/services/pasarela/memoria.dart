/// Fuera del navegador (pruebas): se anotan las salidas a la pasarela.
final salidas = <String>[];

/// Dirección base de la web, para que la pasarela sepa a dónde volver.
String origenWeb() => 'http://localhost';

void irAPasarela(String url) => salidas.add(url);

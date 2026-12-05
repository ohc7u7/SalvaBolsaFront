import '../../../models/finanzas.dart';
import '../../../services/formato.dart';

/// Campos del formulario de la cuenta de abono, en el orden de la página.
const camposCuenta = ['titular', 'rut', 'banco', 'tipo', 'numero'];
const maxTextoCuenta = 100;

/// Errores por campo y, si no hay, los datos listos para el contrato.
({Map<String, String> errores, DatosCuentaAbono? datos}) validarCuenta({
  required String titular,
  required String rut,
  required String banco,
  required String? tipo,
  required String numero,
}) {
  final rutLimpio = leerRut(rut);
  final numeroLimpio = numero.replaceAll(RegExp(r'[\s-]'), '');
  final errores = <String, String>{
    'titular': ?revisarTexto(
      titular,
      maxTextoCuenta,
      'Escribe el nombre del titular.',
    ),
    if (rut.trim().isEmpty)
      'rut': 'Escribe el RUT del titular.'
    else if (rutLimpio == null)
      'rut':
          'Revisa el RUT: debe ser como 76543210-3, con su dígito '
          'verificador correcto.',
    'banco': ?revisarTexto(banco, maxTextoCuenta, 'Escribe el banco.'),
    if (tipo == null) 'tipo': 'Elige el tipo de cuenta.',
    if (!RegExp(r'^\d{6,20}$').hasMatch(numeroLimpio))
      'numero': 'Escribe solo números, entre 6 y 20 dígitos.',
  };
  if (errores.isNotEmpty) return (errores: errores, datos: null);
  return (
    errores: errores,
    datos: DatosCuentaAbono(
      titular: titular.trim(),
      rutTitular: rutLimpio!,
      banco: banco.trim(),
      tipoCuenta: tipo!,
      numeroCuenta: numeroLimpio,
    ),
  );
}

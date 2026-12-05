/// Saldo, retiros de fondos y cuenta de abono del comercio (RF-06, RF-14 y
/// RF-15). Los datos bancarios llegan enmascarados y solo viven en memoria.
library;

const tiposCuenta = {
  'CORRIENTE': 'Cuenta corriente',
  'VISTA': 'Cuenta vista',
  'AHORRO': 'Cuenta de ahorro',
  'CUENTA_RUT': 'CuentaRUT',
};

/// Insignias de fondos de la SRS.
const estadosRetiroFondos = {
  'EN_TRANSFERENCIA': 'En transferencia',
  'TRANSFERIDO': 'Transferido',
  'FALLIDO_REVERTIDO': 'Falló · Devuelto al saldo',
};

class CuentaAbono {
  const CuentaAbono({
    required this.titular,
    required this.banco,
    required this.tipoCuenta,
    required this.numeroEnmascarado,
  });
  final String titular, banco, tipoCuenta, numeroEnmascarado;

  /// "Cuenta corriente ****4821".
  String get resumen =>
      '${tiposCuenta[tipoCuenta] ?? tipoCuenta} $numeroEnmascarado';

  factory CuentaAbono.fromJson(Map<String, dynamic> j) => CuentaAbono(
    titular: j['titular'] as String,
    banco: j['banco'] as String,
    tipoCuenta: j['tipoCuenta'] as String,
    numeroEnmascarado: j['numeroEnmascarado'] as String,
  );
}

/// Lo que se envía al registrar la cuenta. No se guarda en el navegador.
class DatosCuentaAbono {
  const DatosCuentaAbono({
    required this.titular,
    required this.rutTitular,
    required this.banco,
    required this.tipoCuenta,
    required this.numeroCuenta,
  });
  final String titular, rutTitular, banco, tipoCuenta, numeroCuenta;
  Map<String, dynamic> toJson() => {
    'titular': titular,
    'rutTitular': rutTitular,
    'banco': banco,
    'tipoCuenta': tipoCuenta,
    'numeroCuenta': numeroCuenta,
  };
}

class Saldo {
  const Saldo({
    required this.enCustodia,
    required this.disponible,
    required this.enTransferencia,
    required this.totalTransferido,
    required this.umbralRetiro,
    required this.retiroHabilitado,
    this.cuentaAbono,
  });
  final int enCustodia, disponible, enTransferencia, totalTransferido;
  final int umbralRetiro;
  final bool retiroHabilitado;
  final CuentaAbono? cuentaAbono;

  factory Saldo.fromJson(Map<String, dynamic> j) => Saldo(
    enCustodia: (j['enCustodia'] as num).toInt(),
    disponible: (j['disponible'] as num).toInt(),
    enTransferencia: (j['enTransferencia'] as num).toInt(),
    totalTransferido: (j['totalTransferido'] as num).toInt(),
    umbralRetiro: (j['umbralRetiro'] as num).toInt(),
    retiroHabilitado: j['retiroHabilitado'] as bool,
    cuentaAbono: j['cuentaAbono'] == null
        ? null
        : CuentaAbono.fromJson(j['cuentaAbono']),
  );
}

class IntentoTransferencia {
  const IntentoTransferencia(this.intento, this.ejecutadoEn, this.resultado);
  final int intento;
  final DateTime ejecutadoEn;

  /// ACEPTADA, RECHAZADA o SIN_RESPUESTA.
  final String resultado;
}

class RetiroFondos {
  const RetiroFondos({
    required this.retiroFondosId,
    required this.monto,
    required this.estado,
    required this.cuentaDestino,
    required this.solicitadoEn,
    this.transferidoEn,
    required this.intentos,
  });
  final String retiroFondosId, estado;
  final int monto;
  final CuentaAbono cuentaDestino;
  final DateTime solicitadoEn;
  final DateTime? transferidoEn;
  final List<IntentoTransferencia> intentos;

  factory RetiroFondos.fromJson(Map<String, dynamic> j) => RetiroFondos(
    retiroFondosId: j['retiroFondosId'] as String,
    monto: (j['monto'] as num).toInt(),
    estado: j['estado'] as String,
    cuentaDestino: CuentaAbono.fromJson(j['cuentaDestino']),
    solicitadoEn: DateTime.parse(j['solicitadoEn'] as String),
    transferidoEn: j['transferidoEn'] == null
        ? null
        : DateTime.parse(j['transferidoEn'] as String),
    intentos: [
      for (final i in j['intentos'] as List? ?? const [])
        IntentoTransferencia(
          (i['intento'] as num).toInt(),
          DateTime.parse(i['ejecutadoEn'] as String),
          i['resultado'] as String,
        ),
    ],
  );
}

class PaginaRetirosFondos {
  const PaginaRetirosFondos(this.items, this.totalPaginas);
  final List<RetiroFondos> items;
  final int totalPaginas;

  factory PaginaRetirosFondos.fromJson(Map<String, dynamic> j) =>
      PaginaRetirosFondos([
        for (final r in j['items'] as List) RetiroFondos.fromJson(r),
      ], ((j['meta'] as Map)['totalPages'] as num).toInt());
}

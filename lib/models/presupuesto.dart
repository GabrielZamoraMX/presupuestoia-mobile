import 'concepto.dart';

class Presupuesto {
  final int? id;

  final String cliente;
  final String obra;
  final String lugar;
  final String atencion;

  final String? folio;
  final int version;
  final DateTime fecha;

  final double subtotal;
  final double iva;
  final double total;

  final List<Concepto> conceptos;

  const Presupuesto({
    this.id,
    required this.cliente,
    required this.obra,
    required this.lugar,
    required this.atencion,
    this.folio,
    this.version = 0,
    required this.fecha,
    required this.subtotal,
    required this.iva,
    required this.total,
    required this.conceptos,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cliente': cliente,
      'obra': obra,
      'lugar': lugar,
      'atencion': atencion,
      'folio': folio,
      'version': version,
      'fecha': fecha.toIso8601String(),
      'subtotal': subtotal,
      'iva': iva,
      'total': total,
    };
  }

  factory Presupuesto.fromMap(
    Map<String, dynamic> map,
    List<Concepto> conceptos,
  ) {
    return Presupuesto(
      id: map['id'] as int?,
      cliente: map['cliente'] as String,
      obra: map['obra'] as String,
      lugar: map['lugar'] as String,
      atencion: map['atencion'] as String,
      folio: map['folio'] as String?,
      version: (map['version'] as num?)?.toInt() ?? 0,
      fecha: DateTime.parse(map['fecha'] as String),
      subtotal: (map['subtotal'] as num).toDouble(),
      iva: (map['iva'] as num).toDouble(),
      total: (map['total'] as num).toDouble(),
      conceptos: conceptos,
    );
  }

  Presupuesto copyWith({
    int? id,
    String? cliente,
    String? obra,
    String? lugar,
    String? atencion,
    String? folio,
    int? version,
    DateTime? fecha,
    double? subtotal,
    double? iva,
    double? total,
    List<Concepto>? conceptos,
  }) {
    return Presupuesto(
      id: id ?? this.id,
      cliente: cliente ?? this.cliente,
      obra: obra ?? this.obra,
      lugar: lugar ?? this.lugar,
      atencion: atencion ?? this.atencion,
      folio: folio ?? this.folio,
      version: version ?? this.version,
      fecha: fecha ?? this.fecha,
      subtotal: subtotal ?? this.subtotal,
      iva: iva ?? this.iva,
      total: total ?? this.total,
      conceptos: conceptos ?? this.conceptos,
    );
  }
}

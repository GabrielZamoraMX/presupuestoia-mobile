class Concepto {
  final int? id;
  final int? presupuestoId;
  final String concepto;
  final double cantidad;
  final String unidad;
  final double precioUnitario;
  final double total;

  const Concepto({
    this.id,
    this.presupuestoId,
    required this.concepto,
    required this.cantidad,
    required this.unidad,
    required this.precioUnitario,
    required this.total,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'presupuesto_id': presupuestoId,
      'concepto': concepto,
      'cantidad': cantidad,
      'unidad': unidad,
      'precio_unitario': precioUnitario,
      'total': total,
    };
  }

  factory Concepto.fromMap(Map<String, dynamic> map) {
    return Concepto(
      id: map['id'],
      presupuestoId: map['presupuesto_id'],
      concepto: map['concepto'],
      cantidad: (map['cantidad'] as num).toDouble(),
      unidad: map['unidad'],
      precioUnitario: (map['precio_unitario'] as num).toDouble(),
      total: (map['total'] as num).toDouble(),
    );
  }
}

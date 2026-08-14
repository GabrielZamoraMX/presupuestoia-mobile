class Configuracion {
  final int id;
  final String empresa;
  final String responsable1;
  final String responsable2;
  final String rfc;
  final String direccion;
  final String correo;
  final String telefono;
  final double ivaPorcentaje;
  final String leyenda;

  const Configuracion({
    this.id = 1,
    required this.empresa,
    required this.responsable1,
    required this.responsable2,
    required this.rfc,
    required this.direccion,
    required this.correo,
    required this.telefono,
    required this.ivaPorcentaje,
    required this.leyenda,
  });

  factory Configuracion.defaults() {
    return const Configuracion(
      empresa: 'CARPINTERÍA ROAL',
      responsable1: 'Mtro. Rosalio Alba Alvarado',
      responsable2: 'Angelica Argelia Alba Corzas',
      rfc: 'AACA020410QB8',
      direccion:
          'Priv. Rio de Janeiro 15509, Ampliación Playas del Sur, Puebla',
      correo: 'carpinteriaroal@gmail.com',
      telefono: '2222 755137',
      ivaPorcentaje: 16,
      leyenda:
          'TODOS LOS CONCEPTOS CONTEMPLAN HERRAMIENTAS, MANO DE OBRA Y '
          'TODO LO NECESARIO PARA SU CORRECTA EJECUCIÓN. CUALQUIER '
          'ADICIONAL SE COBRARÁ SOBRE EL PRESUPUESTO ORIGINAL.',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'empresa': empresa,
      'responsable1': responsable1,
      'responsable2': responsable2,
      'rfc': rfc,
      'direccion': direccion,
      'correo': correo,
      'telefono': telefono,
      'iva_porcentaje': ivaPorcentaje,
      'leyenda': leyenda,
    };
  }

  factory Configuracion.fromMap(Map<String, dynamic> map) {
    return Configuracion(
      id: (map['id'] as num?)?.toInt() ?? 1,
      empresa: map['empresa'] as String,
      responsable1: map['responsable1'] as String,
      responsable2: map['responsable2'] as String,
      rfc: map['rfc'] as String,
      direccion: map['direccion'] as String,
      correo: map['correo'] as String,
      telefono: map['telefono'] as String,
      ivaPorcentaje: (map['iva_porcentaje'] as num).toDouble(),
      leyenda: map['leyenda'] as String,
    );
  }

  Configuracion copyWith({
    String? empresa,
    String? responsable1,
    String? responsable2,
    String? rfc,
    String? direccion,
    String? correo,
    String? telefono,
    double? ivaPorcentaje,
    String? leyenda,
  }) {
    return Configuracion(
      id: id,
      empresa: empresa ?? this.empresa,
      responsable1: responsable1 ?? this.responsable1,
      responsable2: responsable2 ?? this.responsable2,
      rfc: rfc ?? this.rfc,
      direccion: direccion ?? this.direccion,
      correo: correo ?? this.correo,
      telefono: telefono ?? this.telefono,
      ivaPorcentaje: ivaPorcentaje ?? this.ivaPorcentaje,
      leyenda: leyenda ?? this.leyenda,
    );
  }
}

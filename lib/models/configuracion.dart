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
  final String logoPath;
  final String prefijoFolio;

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
    required this.logoPath,
    required this.prefijoFolio,
  });

  factory Configuracion.defaults() {
    return const Configuracion(
      empresa: '',
      responsable1: '',
      responsable2: '',
      rfc: '',
      direccion: '',
      correo: '',
      telefono: '',
      ivaPorcentaje: 16,
      leyenda: '',
      logoPath: '',
      prefijoFolio: 'PRE',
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
      'logo_path': logoPath,
      'prefijo_folio': prefijoFolio,
    };
  }

  factory Configuracion.fromMap(Map<String, dynamic> map) {
    return Configuracion(
      id: (map['id'] as num?)?.toInt() ?? 1,
      empresa: (map['empresa'] as String?) ?? '',
      responsable1: (map['responsable1'] as String?) ?? '',
      responsable2: (map['responsable2'] as String?) ?? '',
      rfc: (map['rfc'] as String?) ?? '',
      direccion: (map['direccion'] as String?) ?? '',
      correo: (map['correo'] as String?) ?? '',
      telefono: (map['telefono'] as String?) ?? '',
      ivaPorcentaje: (map['iva_porcentaje'] as num?)?.toDouble() ?? 16,
      leyenda: (map['leyenda'] as String?) ?? '',
      logoPath: (map['logo_path'] as String?) ?? '',
      prefijoFolio: ((map['prefijo_folio'] as String?) ?? 'PRE').toUpperCase(),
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
    String? logoPath,
    String? prefijoFolio,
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
      logoPath: logoPath ?? this.logoPath,
      prefijoFolio: prefijoFolio ?? this.prefijoFolio,
    );
  }
}

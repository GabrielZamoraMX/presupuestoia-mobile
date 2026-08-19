import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/concepto.dart';
import '../models/configuracion.dart';
import '../models/presupuesto.dart';

class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _crearDatabase();

    return _database!;
  }

  Future<Database> _crearDatabase() async {
    final rutaBaseDatos = await getDatabasesPath();
    final ruta = join(rutaBaseDatos, 'presupuestoia.db');

    return openDatabase(
      ruta,
      version: 4,
      onCreate: _crearTablas,
      onUpgrade: _actualizarBaseDatos,
    );
  }

  Future<void> _crearTablas(Database db, int version) async {
    await db.execute('''
      CREATE TABLE presupuestos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cliente TEXT NOT NULL,
        obra TEXT NOT NULL,
        lugar TEXT NOT NULL,
        atencion TEXT NOT NULL,
        folio TEXT,
        version INTEGER NOT NULL DEFAULT 0,
        fecha TEXT NOT NULL,
        subtotal REAL NOT NULL,
        iva REAL NOT NULL,
        total REAL NOT NULL
      )
      ''');

    await db.execute('''
      CREATE TABLE conceptos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        presupuesto_id INTEGER NOT NULL,
        concepto TEXT NOT NULL,
        cantidad REAL NOT NULL,
        unidad TEXT NOT NULL,
        precio_unitario REAL NOT NULL,
        total REAL NOT NULL,

        FOREIGN KEY (presupuesto_id)
          REFERENCES presupuestos(id)
          ON DELETE CASCADE
      )
      ''');

    await db.execute('''
      CREATE TABLE configuracion (
        id INTEGER PRIMARY KEY,
        empresa TEXT NOT NULL,
        responsable1 TEXT NOT NULL,
        responsable2 TEXT NOT NULL,
        rfc TEXT NOT NULL,
        direccion TEXT NOT NULL,
        correo TEXT NOT NULL,
        telefono TEXT NOT NULL,
        iva_porcentaje REAL NOT NULL,
        leyenda TEXT NOT NULL,
        logo_path TEXT NOT NULL DEFAULT '',
        prefijo_folio TEXT NOT NULL DEFAULT 'PRE'
      )
      ''');

    await db.insert(
      'configuracion',
      Configuracion.defaults().toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _actualizarBaseDatos(
    Database db,
    int versionAnterior,
    int versionNueva,
  ) async {
    if (versionAnterior < 2) {
      await db.execute(
        'ALTER TABLE presupuestos '
        'ADD COLUMN version INTEGER NOT NULL DEFAULT 0',
      );

      final existentes = await db.query(
        'presupuestos',
        columns: ['id', 'folio'],
      );

      for (final fila in existentes) {
        final id = fila['id'] as int;
        final folioActual = fila['folio'] as String?;

        if (folioActual == null || folioActual.trim().isEmpty) {
          await db.update(
            'presupuestos',
            {'folio': _folioBase(id, 'PRE'), 'version': 0},
            where: 'id = ?',
            whereArgs: [id],
          );
        }
      }
    }

    if (versionAnterior < 3) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS configuracion (
          id INTEGER PRIMARY KEY,
          empresa TEXT NOT NULL,
          responsable1 TEXT NOT NULL,
          responsable2 TEXT NOT NULL,
          rfc TEXT NOT NULL,
          direccion TEXT NOT NULL,
          correo TEXT NOT NULL,
          telefono TEXT NOT NULL,
          iva_porcentaje REAL NOT NULL,
          leyenda TEXT NOT NULL,
          logo_path TEXT NOT NULL DEFAULT '',
          prefijo_folio TEXT NOT NULL DEFAULT 'PRE'
        )
        ''');

      final existeConfiguracion = await db.query(
        'configuracion',
        where: 'id = ?',
        whereArgs: [1],
        limit: 1,
      );

      if (existeConfiguracion.isEmpty) {
        await db.insert('configuracion', Configuracion.defaults().toMap());
      }
    }

    if (versionAnterior >= 3 && versionAnterior < 4) {
      await db.execute(
        "ALTER TABLE configuracion ADD COLUMN logo_path TEXT NOT NULL DEFAULT ''",
      );
      await db.execute(
        "ALTER TABLE configuracion ADD COLUMN prefijo_folio TEXT NOT NULL DEFAULT 'PRE'",
      );
    }
  }

  static String _prefijoSeguro(String prefijo) {
    final limpio = prefijo.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
    return RegExp(r'^[A-Z]{3}$').hasMatch(limpio) ? limpio : 'PRE';
  }

  static String _folioBase(int id, String prefijo) {
    return '${_prefijoSeguro(prefijo)}-${id.toString().padLeft(4, '0')}';
  }

  static String _folioConVersion(String folioActual, int version) {
    final base = folioActual.split('.').first;

    if (version <= 0) {
      return base;
    }

    return '$base.$version';
  }

  Future<Presupuesto> guardarPresupuesto(Presupuesto presupuesto) async {
    final db = await database;
    final configuracion = await obtenerConfiguracion();

    return db.transaction((txn) async {
      final datosPresupuesto = presupuesto.toMap();

      datosPresupuesto.remove('id');
      datosPresupuesto['folio'] = null;
      datosPresupuesto['version'] = 0;

      final presupuestoId = await txn.insert('presupuestos', datosPresupuesto);

      final folio = _folioBase(presupuestoId, configuracion.prefijoFolio);

      await txn.update(
        'presupuestos',
        {'folio': folio, 'version': 0},
        where: 'id = ?',
        whereArgs: [presupuestoId],
      );

      for (final concepto in presupuesto.conceptos) {
        final datosConcepto = concepto.toMap();

        datosConcepto['presupuesto_id'] = presupuestoId;
        datosConcepto.remove('id');

        await txn.insert('conceptos', datosConcepto);
      }

      return presupuesto.copyWith(id: presupuestoId, folio: folio, version: 0);
    });
  }

  Future<List<Presupuesto>> obtenerPresupuestos() async {
    final db = await database;

    final resultado = await db.query('presupuestos', orderBy: 'fecha DESC');

    final presupuestos = <Presupuesto>[];

    for (final fila in resultado) {
      final id = fila['id'] as int;
      final conceptos = await obtenerConceptos(id);

      presupuestos.add(Presupuesto.fromMap(fila, conceptos));
    }

    return presupuestos;
  }

  Future<Presupuesto?> obtenerPresupuesto(int id) async {
    final db = await database;

    final resultado = await db.query(
      'presupuestos',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (resultado.isEmpty) {
      return null;
    }

    final conceptos = await obtenerConceptos(id);

    return Presupuesto.fromMap(resultado.first, conceptos);
  }

  Future<List<Concepto>> obtenerConceptos(int presupuestoId) async {
    final db = await database;

    final resultado = await db.query(
      'conceptos',
      where: 'presupuesto_id = ?',
      whereArgs: [presupuestoId],
      orderBy: 'id ASC',
    );

    return resultado.map((fila) => Concepto.fromMap(fila)).toList();
  }

  Future<Presupuesto> actualizarPresupuesto(
    Presupuesto presupuesto, {
    bool incrementarVersion = true,
  }) async {
    if (presupuesto.id == null) {
      throw Exception('No se puede actualizar un presupuesto sin ID.');
    }

    final db = await database;
    final configuracion = await obtenerConfiguracion();

    return db.transaction((txn) async {
      final actual = await txn.query(
        'presupuestos',
        columns: ['folio', 'version', 'fecha'],
        where: 'id = ?',
        whereArgs: [presupuesto.id],
        limit: 1,
      );

      if (actual.isEmpty) {
        throw Exception('El presupuesto que intentas actualizar ya no existe.');
      }

      final folioActual =
          (actual.first['folio'] as String?) ??
          _folioBase(presupuesto.id!, configuracion.prefijoFolio);

      final versionActual = (actual.first['version'] as num?)?.toInt() ?? 0;

      final nuevaVersion = incrementarVersion
          ? versionActual + 1
          : versionActual;
      final nuevoFolio = incrementarVersion
          ? _folioConVersion(folioActual, nuevaVersion)
          : folioActual;

      final presupuestoActualizado = presupuesto.copyWith(
        id: presupuesto.id,
        folio: nuevoFolio,
        version: nuevaVersion,
      );

      final datosPresupuesto = presupuestoActualizado.toMap();

      datosPresupuesto.remove('id');

      await txn.update(
        'presupuestos',
        datosPresupuesto,
        where: 'id = ?',
        whereArgs: [presupuesto.id],
      );

      await txn.delete(
        'conceptos',
        where: 'presupuesto_id = ?',
        whereArgs: [presupuesto.id],
      );

      for (final concepto in presupuesto.conceptos) {
        final datosConcepto = concepto.toMap();

        datosConcepto['presupuesto_id'] = presupuesto.id;
        datosConcepto.remove('id');

        await txn.insert('conceptos', datosConcepto);
      }

      return presupuestoActualizado;
    });
  }

  Future<Configuracion> obtenerConfiguracion() async {
    final db = await database;

    final resultado = await db.query(
      'configuracion',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (resultado.isEmpty) {
      final defaults = Configuracion.defaults();

      await db.insert(
        'configuracion',
        defaults.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      return defaults;
    }

    return Configuracion.fromMap(resultado.first);
  }

  Future<void> guardarConfiguracion(Configuracion configuracion) async {
    final db = await database;

    await db.insert(
      'configuracion',
      configuracion.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Configuracion> restaurarConfiguracion() async {
    final defaults = Configuracion.defaults();

    await guardarConfiguracion(defaults);

    return defaults;
  }

  Future<void> eliminarPresupuesto(int id) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        'conceptos',
        where: 'presupuesto_id = ?',
        whereArgs: [id],
      );

      await txn.delete('presupuestos', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<List<Presupuesto>> buscarPresupuestos(String texto) async {
    final db = await database;

    final busqueda = '%${texto.trim()}%';

    final resultado = await db.query(
      'presupuestos',
      where: '''
        cliente LIKE ?
        OR obra LIKE ?
        OR folio LIKE ?
      ''',
      whereArgs: [busqueda, busqueda, busqueda],
      orderBy: 'fecha DESC',
    );

    final presupuestos = <Presupuesto>[];

    for (final fila in resultado) {
      final id = fila['id'] as int;
      final conceptos = await obtenerConceptos(id);

      presupuestos.add(Presupuesto.fromMap(fila, conceptos));
    }

    return presupuestos;
  }
}

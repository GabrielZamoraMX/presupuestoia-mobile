import 'dart:io';
import 'dart:typed_data';
import 'package:excel_plus/excel_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

import '../models/configuracion.dart';
import 'database_service.dart';

class ExcelService {
  static const String _mimeType =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

  static Future<Uint8List> generarExcel({
    required String folio,
    required String cliente,
    required String obra,
    required String lugar,
    required String atencion,
    required List<Map<String, dynamic>> conceptos,
    required double subtotal,
    required double iva,
    required double total,
  }) async {
    final configuracion = await DatabaseService.instance.obtenerConfiguracion();

    final excel = Excel.createExcel();

    // Excel.createExcel() crea "Sheet1" por defecto.
    excel.rename('Sheet1', 'Presupuesto');
    excel.setDefaultSheet('Presupuesto');

    final sheet = excel['Presupuesto'];

    _configurarColumnas(sheet);
    _crearEncabezado(
      sheet: sheet,
      configuracion: configuracion,
      folio: folio,
      cliente: cliente,
      obra: obra,
      lugar: lugar,
    );

    final primeraFilaConceptos = 5;

    _crearCabeceraTabla(sheet, 4);

    for (int i = 0; i < conceptos.length; i++) {
      final filaExcel = primeraFilaConceptos + i;
      final item = conceptos[i];

      _crearFilaConcepto(
        sheet: sheet,
        fila: filaExcel,
        numero: i + 1,
        concepto: item['concepto']?.toString() ?? '',
        unidad: item['unidad']?.toString() ?? '',
        cantidad: _aDouble(item['cantidad']),
        precioUnitario: _precioUnitario(item),
      );
    }

    final filaResumen = primeraFilaConceptos + conceptos.length;

    _crearResumen(
      sheet: sheet,
      filaInicio: filaResumen,
      primeraFilaConceptos: primeraFilaConceptos,
      ultimaFilaConceptos: filaResumen - 1,
      configuracion: configuracion,
      subtotal: subtotal,
      iva: iva,
      total: total,
    );

    _crearPie(
      sheet: sheet,
      filaInicio: filaResumen + 3,
      configuracion: configuracion,
      atencion: atencion,
    );

    // Inserta el logotipo configurado por el usuario, si existe.
    if (configuracion.logoPath.trim().isNotEmpty) {
      final archivoLogo = File(configuracion.logoPath);
      if (await archivoLogo.exists()) {
        final logoData = await archivoLogo.readAsBytes();
        sheet.insertImage(
          logoData,
          anchor: CellIndex.indexByString('E1'),
          width: 116,
          height: 58,
        );
      }
    }

    // Calcula las fórmulas antes de guardar para que Excel
    // abra mostrando los importes actualizados.
    excel.recalculate();

    final bytes = excel.save();

    if (bytes == null) {
      throw Exception('No fue posible generar el archivo Excel.');
    }

    return Uint8List.fromList(bytes);
  }

  static String _limpiarNombreArchivo(String texto) {
    final limpio = texto
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');

    return limpio.isEmpty ? 'PRESUPUESTO' : limpio;
  }

  static String _nombreArchivo({required String folio, required String obra}) {
    final folioSeguro = _limpiarNombreArchivo(folio.trim());
    final obraSegura = _limpiarNombreArchivo(obra.trim());

    return folio.trim().isEmpty
        ? 'Presupuesto_$obraSegura.xlsx'
        : '${folioSeguro}_$obraSegura.xlsx';
  }

  static Future<String> guardarExcelEnDescargas({
    required String folio,
    required String cliente,
    required String obra,
    required String lugar,
    required String atencion,
    required List<Map<String, dynamic>> conceptos,
    required double subtotal,
    required double iva,
    required double total,
  }) async {
    final bytes = await generarExcel(
      folio: folio,
      cliente: cliente,
      obra: obra,
      lugar: lugar,
      atencion: atencion,
      conceptos: conceptos,
      subtotal: subtotal,
      iva: iva,
      total: total,
    );

    final downloads = await getDownloadsDirectory();

    if (downloads == null) {
      throw Exception(
        'No fue posible localizar la carpeta Descargas del dispositivo.',
      );
    }

    final carpeta = Directory(
      '${downloads.path}${Platform.pathSeparator}PresupuestoIA',
    );

    if (!await carpeta.exists()) {
      await carpeta.create(recursive: true);
    }

    final archivo = File(
      '${carpeta.path}'
      '${Platform.pathSeparator}'
      '${_nombreArchivo(folio: folio, obra: obra)}',
    );

    await archivo.writeAsBytes(bytes, flush: true);

    return archivo.path;
  }

  static Future<void> abrirExcel({required String rutaArchivo}) async {
    final resultado = await OpenFilex.open(rutaArchivo);
    if (resultado.type != ResultType.done) {
      throw Exception(resultado.message);
    }
  }

  static Future<void> compartirExcelGuardado({
    required String rutaArchivo,
    required String folio,
  }) async {
    final archivo = File(rutaArchivo);

    if (!await archivo.exists()) {
      throw Exception('El archivo Excel ya no se encuentra disponible.');
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(archivo.path, mimeType: _mimeType)],
        title: 'Presupuesto $folio',
        subject: 'Presupuesto $folio',
      ),
    );
  }

  static void _configurarColumnas(Sheet sheet) {
    // Proporciones del formato de presupuesto.
    sheet.setColumnWidth(0, 6.3); // NO.
    sheet.setColumnWidth(1, 34.5); // CONCEPTO
    sheet.setColumnWidth(2, 10.2); // CANTIDAD
    sheet.setColumnWidth(3, 9.3); // UNIDAD
    sheet.setColumnWidth(4, 14.5); // PRECIO UNITARIO
    sheet.setColumnWidth(5, 13.5); // TOTAL
  }

  static void _crearEncabezado({
    required Sheet sheet,
    required Configuracion configuracion,
    required String folio,
    required String cliente,
    required String obra,
    required String lugar,
  }) {
    final estiloTexto = CellStyle(
      fontSize: 10,
      verticalAlign: VerticalAlign.Center,
      textWrapping: TextWrapping.WrapText,
    );

    final estiloBorde = _estiloConBorde(
      fontSize: 10,
      verticalAlign: VerticalAlign.Center,
      textWrapping: TextWrapping.WrapText,
    );

    // Datos del negocio a la izquierda; logo a la derecha.
    sheet.merge(
      CellIndex.indexByString('A1'),
      CellIndex.indexByString('D1'),
      customValue: TextCellValue(
        '${configuracion.responsable1}\n'
        '${configuracion.responsable2}\n'
        'RFC: ${configuracion.rfc}\n'
        '${configuracion.direccion}\n'
        '${configuracion.correo}\n'
        'Cel: ${configuracion.telefono}',
      ),
    );

    sheet.setMergedCellStyle(CellIndex.indexByString('A1'), estiloBorde);

    sheet.merge(CellIndex.indexByString('E1'), CellIndex.indexByString('F1'));

    sheet.setMergedCellStyle(CellIndex.indexByString('E1'), estiloBorde);

    sheet.setRowHeight(0, 82);

    // Cliente / obra / lugar.
    sheet.merge(
      CellIndex.indexByString('A2'),
      CellIndex.indexByString('F2'),
      customValue: TextCellValue(
        'Cliente: ${cliente.toUpperCase()}\n'
        'Obra: ${obra.toUpperCase()}\n'
        'Lugar: ${lugar.toUpperCase()}',
      ),
    );

    sheet.setMergedCellStyle(CellIndex.indexByString('A2'), estiloBorde);

    sheet.setRowHeight(1, 48);

    // Título.
    sheet.merge(
      CellIndex.indexByString('A3'),
      CellIndex.indexByString('F3'),
      customValue: TextCellValue('PRESUPUESTO'),
    );

    sheet.setMergedCellStyle(
      CellIndex.indexByString('A3'),
      CellStyle(
        bold: true,
        fontSize: 11,
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
        leftBorder: _bordeFino(),
        rightBorder: _bordeFino(),
        topBorder: _bordeFino(),
        bottomBorder: _bordeFino(),
      ),
    );

    sheet.setRowHeight(2, 25);

    // Folio y fecha se mantienen discretos: son datos administrativos.
    sheet.updateCell(
      CellIndex.indexByString('A4'),
      TextCellValue(folio),
      cellStyle: estiloTexto.copyWith(fontSizeVal: 8),
    );

    sheet.updateCell(
      CellIndex.indexByString('F4'),
      DateCellValue(
        year: DateTime.now().year,
        month: DateTime.now().month,
        day: DateTime.now().day,
      ),
      cellStyle: CellStyle(
        fontSize: 9,
        horizontalAlign: HorizontalAlign.Right,
        verticalAlign: VerticalAlign.Center,
        numberFormat: NumFormat.custom(formatCode: 'dd-mmm-yyyy'),
      ),
    );
  }

  static void _crearCabeceraTabla(Sheet sheet, int fila) {
    const encabezados = [
      'NO.',
      'CONCEPTO',
      'CANTIDAD',
      'UNIDAD',
      'PRECIO UNITARIO',
      'TOTAL',
    ];

    final estilo = _estiloConBorde(
      bold: true,
      fontSize: 9,
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
      textWrapping: TextWrapping.WrapText,
    );

    for (int columna = 0; columna < encabezados.length; columna++) {
      sheet.updateCell(
        CellIndex.indexByColumnRow(columnIndex: columna, rowIndex: fila - 1),
        TextCellValue(encabezados[columna]),
        cellStyle: estilo,
      );
    }

    sheet.setRowHeight(fila - 1, 28);
  }

  static void _crearFilaConcepto({
    required Sheet sheet,
    required int fila,
    required int numero,
    required String concepto,
    required String unidad,
    required double cantidad,
    required double precioUnitario,
  }) {
    final rowIndex = fila - 1;

    final estiloCentro = _estiloConBorde(
      fontSize: 9,
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );

    final estiloConcepto = _estiloConBorde(
      fontSize: 8,
      horizontalAlign: HorizontalAlign.Left,
      verticalAlign: VerticalAlign.Center,
      textWrapping: TextWrapping.WrapText,
    );

    final estiloMoneda = _estiloConBorde(
      fontSize: 9,
      horizontalAlign: HorizontalAlign.Right,
      verticalAlign: VerticalAlign.Center,
      numberFormat: NumFormat.custom(formatCode: r'$#,##0.00'),
    );

    final estiloTotal = _estiloConBorde(
      bold: true,
      fontSize: 9,
      horizontalAlign: HorizontalAlign.Right,
      verticalAlign: VerticalAlign.Center,
      numberFormat: NumFormat.custom(formatCode: r'$#,##0.00'),
    );

    sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex),
      TextCellValue('$numero.-'),
      cellStyle: estiloCentro,
    );

    sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex),
      TextCellValue(concepto.toUpperCase()),
      cellStyle: estiloConcepto,
    );

    sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex),
      DoubleCellValue(cantidad),
      cellStyle: estiloCentro,
    );

    sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIndex),
      TextCellValue(unidad),
      cellStyle: estiloCentro,
    );

    sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowIndex),
      DoubleCellValue(precioUnitario),
      cellStyle: estiloMoneda,
    );

    // Total editable mediante fórmula.
    sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: rowIndex),
      FormulaCellValue('C$fila*E$fila'),
      cellStyle: estiloTotal,
    );

    // Altura dinámica, sin estirar innecesariamente.
    final lineasEstimadas = (concepto.length / 48).ceil().clamp(1, 6);

    final altura = 20.0 + (lineasEstimadas * 9.0);

    sheet.setRowHeight(rowIndex, altura < 48 ? 48 : altura);
  }

  static void _crearResumen({
    required Sheet sheet,
    required int filaInicio,
    required int primeraFilaConceptos,
    required int ultimaFilaConceptos,
    required Configuracion configuracion,
    required double subtotal,
    required double iva,
    required double total,
  }) {
    final filaSubtotal = filaInicio;
    final filaIva = filaInicio + 1;
    final filaTotal = filaInicio + 2;

    sheet.merge(
      CellIndex.indexByString('A$filaSubtotal'),
      CellIndex.indexByString('C$filaTotal'),
      customValue: TextCellValue(configuracion.leyenda),
    );

    sheet.setMergedCellStyle(
      CellIndex.indexByString('A$filaSubtotal'),
      _estiloConBorde(
        fontSize: 7,
        verticalAlign: VerticalAlign.Center,
        textWrapping: TextWrapping.WrapText,
      ),
    );

    _crearFilaResumen(
      sheet: sheet,
      fila: filaSubtotal,
      etiqueta: 'SUB. TOTAL',
      formula: ultimaFilaConceptos >= primeraFilaConceptos
          ? 'SUM(F$primeraFilaConceptos:F$ultimaFilaConceptos)'
          : null,
      valorRespaldo: subtotal,
      bold: false,
    );

    _crearFilaResumen(
      sheet: sheet,
      fila: filaIva,
      etiqueta: 'I.V.A. *',
      formula: 'F$filaSubtotal*${configuracion.ivaPorcentaje / 100}',
      valorRespaldo: iva,
      bold: false,
    );

    _crearFilaResumen(
      sheet: sheet,
      fila: filaTotal,
      etiqueta: 'TOTAL',
      formula: 'F$filaSubtotal+F$filaIva',
      valorRespaldo: total,
      bold: true,
    );

    for (int fila = filaSubtotal; fila <= filaTotal; fila++) {
      sheet.setRowHeight(fila - 1, 24);
    }
  }

  static void _crearFilaResumen({
    required Sheet sheet,
    required int fila,
    required String etiqueta,
    required String? formula,
    required double valorRespaldo,
    required bool bold,
  }) {
    sheet.merge(
      CellIndex.indexByString('D$fila'),
      CellIndex.indexByString('E$fila'),
      customValue: TextCellValue(etiqueta),
    );

    sheet.setMergedCellStyle(
      CellIndex.indexByString('D$fila'),
      _estiloConBorde(
        bold: bold,
        fontSize: 9,
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
      ),
    );

    sheet.updateCell(
      CellIndex.indexByString('F$fila'),
      formula == null
          ? DoubleCellValue(valorRespaldo)
          : FormulaCellValue(formula),
      cellStyle: _estiloConBorde(
        bold: bold,
        fontSize: 9,
        horizontalAlign: HorizontalAlign.Right,
        verticalAlign: VerticalAlign.Center,
        numberFormat: NumFormat.custom(formatCode: r'$#,##0.00'),
      ),
    );
  }

  static void _crearPie({
    required Sheet sheet,
    required int filaInicio,
    required Configuracion configuracion,
    required String atencion,
  }) {
    final fila1 = filaInicio;
    final fila2 = filaInicio + 1;
    final fila3 = filaInicio + 2;
    final fila4 = filaInicio + 3;

    // Lado izquierdo: conserva solo el marco exterior. No se dibujan
    // divisiones horizontales entre empresa, responsable, correo y teléfono.
    sheet.merge(
      CellIndex.indexByString('A$fila1'),
      CellIndex.indexByString('B$fila1'),
      customValue: TextCellValue(configuracion.empresa),
    );
    sheet.setMergedCellStyle(
      CellIndex.indexByString('A$fila1'),
      _estiloMarcoPie(
        italic: true,
        fontSize: 10,
        top: true,
        left: true,
        right: true,
      ),
    );

    sheet.merge(
      CellIndex.indexByString('A$fila2'),
      CellIndex.indexByString('B$fila2'),
      customValue: TextCellValue(configuracion.responsable1.toUpperCase()),
    );
    sheet.setMergedCellStyle(
      CellIndex.indexByString('A$fila2'),
      _estiloMarcoPie(
        bold: true,
        fontSize: 9,
        left: true,
        right: true,
      ),
    );

    sheet.merge(
      CellIndex.indexByString('A$fila3'),
      CellIndex.indexByString('B$fila3'),
      customValue: TextCellValue(configuracion.correo),
    );
    sheet.setMergedCellStyle(
      CellIndex.indexByString('A$fila3'),
      _estiloMarcoPie(
        bold: true,
        fontSize: 8,
        left: true,
        right: true,
      ),
    );

    sheet.merge(
      CellIndex.indexByString('A$fila4'),
      CellIndex.indexByString('B$fila4'),
      customValue: TextCellValue('Cel: ${configuracion.telefono}'),
    );
    sheet.setMergedCellStyle(
      CellIndex.indexByString('A$fila4'),
      _estiloMarcoPie(
        bold: true,
        fontSize: 8,
        bottom: true,
        left: true,
        right: true,
      ),
    );

    // Lado derecho: dos zonas de contenido, pero visualmente un solo recuadro
    // exterior sin línea horizontal entre el título y el destinatario.
    sheet.merge(
      CellIndex.indexByString('C$fila1'),
      CellIndex.indexByString('F$fila1'),
      customValue: TextCellValue('Con atención para:'),
    );
    sheet.setMergedCellStyle(
      CellIndex.indexByString('C$fila1'),
      _estiloMarcoPie(
        fontSize: 9,
        top: true,
        right: true,
      ),
    );

    sheet.merge(
      CellIndex.indexByString('C$fila2'),
      CellIndex.indexByString('F$fila4'),
      customValue: TextCellValue(atencion.toUpperCase()),
    );
    sheet.setMergedCellStyle(
      CellIndex.indexByString('C$fila2'),
      _estiloMarcoPie(
        fontSize: 9,
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
        textWrapping: TextWrapping.WrapText,
        bottom: true,
        right: true,
      ),
    );

    for (int fila = fila1; fila <= fila4; fila++) {
      sheet.setRowHeight(fila - 1, 18);
    }
  }

  static CellStyle _estiloMarcoPie({
    bool bold = false,
    bool italic = false,
    int fontSize = 10,
    HorizontalAlign horizontalAlign = HorizontalAlign.Left,
    VerticalAlign verticalAlign = VerticalAlign.Center,
    TextWrapping? textWrapping,
    bool top = false,
    bool bottom = false,
    bool left = false,
    bool right = false,
  }) {
    return CellStyle(
      bold: bold,
      italic: italic,
      fontSize: fontSize,
      horizontalAlign: horizontalAlign,
      verticalAlign: verticalAlign,
      textWrapping: textWrapping,
      topBorder: top ? _bordeFino() : null,
      bottomBorder: bottom ? _bordeFino() : null,
      leftBorder: left ? _bordeFino() : null,
      rightBorder: right ? _bordeFino() : null,
    );
  }

  static CellStyle _estiloConBorde({
    bool bold = false,
    bool italic = false,
    int fontSize = 10,
    HorizontalAlign horizontalAlign = HorizontalAlign.Left,
    VerticalAlign verticalAlign = VerticalAlign.Bottom,
    TextWrapping? textWrapping,
    NumFormat numberFormat = NumFormat.standard_0,
  }) {
    return CellStyle(
      bold: bold,
      italic: italic,
      fontSize: fontSize,
      horizontalAlign: horizontalAlign,
      verticalAlign: verticalAlign,
      textWrapping: textWrapping,
      numberFormat: numberFormat,
      leftBorder: _bordeFino(),
      rightBorder: _bordeFino(),
      topBorder: _bordeFino(),
      bottomBorder: _bordeFino(),
    );
  }

  static Border _bordeFino() {
    return Border(
      borderStyle: BorderStyle.Thin,
      borderColorHex: ExcelColor.black,
    );
  }

  static double _precioUnitario(Map<String, dynamic> item) {
    return _aDouble(item['precio_unitario'] ?? item['precio'] ?? 0);
  }

  static double _aDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString()) ?? 0;
  }
}

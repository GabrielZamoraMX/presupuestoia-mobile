import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/configuracion.dart';
import 'database_service.dart';

class PdfService {
  static const double margenHorizontal = 42;
  static const double margenSuperior = 38;
  static const double margenInferior = 40;

  static const Map<int, pw.TableColumnWidth> _columnWidths = {
    0: pw.FlexColumnWidth(0.08),
    1: pw.FlexColumnWidth(0.38),
    2: pw.FlexColumnWidth(0.11),
    3: pw.FlexColumnWidth(0.11),
    4: pw.FlexColumnWidth(0.16),
    5: pw.FlexColumnWidth(0.16),
  };

  static Future<Uint8List> generarPdf({
    String folio = '',
    String? fecha,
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

    final pdf = pw.Document(
      title: 'Presupuesto',
      author: configuracion.empresa,
      creator: 'PresupuestoIA',
      subject: 'Presupuesto generado con PresupuestoIA',
    );

    pw.ImageProvider? logo;
    if (configuracion.logoPath.trim().isNotEmpty) {
      final archivoLogo = File(configuracion.logoPath);
      if (await archivoLogo.exists()) {
        logo = pw.MemoryImage(await archivoLogo.readAsBytes());
      }
    }
    final fechaDocumento = fecha ?? _fechaActual();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.only(
          left: margenHorizontal,
          right: margenHorizontal,
          top: margenSuperior,
          bottom: margenInferior,
        ),
        header: (context) {
          if (context.pageNumber == 1) {
            return _encabezadoPrimeraPagina(
              configuracion: configuracion,
              logo: logo,
              folio: folio,
              fecha: fechaDocumento,
              cliente: cliente,
              obra: obra,
              lugar: lugar,
            );
          }
          return _cabeceraTabla();
        },
        footer: (context) {
          return _piePagina(
            paginaActual: context.pageNumber,
            totalPaginas: context.pagesCount,
          );
        },
        build: (context) => [
          ..._crearFilasConceptos(conceptos),
          pw.SizedBox(height: 8),
          _bloqueResumenYPie(
            configuracion: configuracion,
            subtotal: subtotal,
            iva: iva,
            total: total,
            atencion: atencion,
          ),
        ],
      ),
    );

    return pdf.save();
  }

  static pw.Widget _encabezadoPrimeraPagina({
    required Configuracion configuracion,
    required pw.ImageProvider? logo,
    required String folio,
    required String fecha,
    required String cliente,
    required String obra,
    required String lugar,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.black, width: 0.7),
          ),
          padding: const pw.EdgeInsets.all(7),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                flex: 5,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      configuracion.empresa,
                      style: pw.TextStyle(
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      configuracion.responsable1,
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                    pw.Text(
                      configuracion.responsable2,
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                    pw.Text(
                      'RFC: ${configuracion.rfc}',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                    pw.Text(
                      configuracion.direccion,
                      style: const pw.TextStyle(fontSize: 8.5),
                    ),
                    pw.Text(
                      configuracion.correo,
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                    pw.Text(
                      'Cel: ${configuracion.telefono}',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Expanded(
                flex: 3,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    if (logo != null)
                      pw.Image(
                        logo,
                        width: 120,
                        height: 58,
                        fit: pw.BoxFit.contain,
                      ),
                    if (folio.trim().isNotEmpty) ...[
                      pw.SizedBox(height: 5),
                      pw.Text(
                        folio,
                        style: pw.TextStyle(
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.black, width: 0.7),
          ),
          padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 5),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Cliente: ${cliente.toUpperCase()}',
                style: const pw.TextStyle(fontSize: 9),
              ),
              pw.Text(
                'Obra: ${obra.toUpperCase()}',
                style: const pw.TextStyle(fontSize: 9),
              ),
              pw.Text('Lugar: $lugar', style: const pw.TextStyle(fontSize: 9)),
            ],
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Row(
          children: [
            pw.Expanded(
              child: pw.Text(
                'PRESUPUESTO',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(width: 8),
            pw.Text(
              _formatearFecha(fecha),
              style: const pw.TextStyle(fontSize: 9),
            ),
          ],
        ),
        pw.SizedBox(height: 8),
        _cabeceraTabla(),
      ],
    );
  }

  static pw.Widget _cabeceraTabla() {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.black, width: 0.65),
      columnWidths: _columnWidths,
      children: [
        pw.TableRow(
          verticalAlignment: pw.TableCellVerticalAlignment.middle,
          children: [
            _celdaEncabezado('NO.'),
            _celdaEncabezado('CONCEPTO'),
            _celdaEncabezado('CANTIDAD'),
            _celdaEncabezado('UNIDAD'),
            _celdaEncabezado('PRECIO\nUNITARIO'),
            _celdaEncabezado('TOTAL'),
          ],
        ),
      ],
    );
  }

  static List<pw.Widget> _crearFilasConceptos(
    List<Map<String, dynamic>> conceptos,
  ) {
    final filas = <pw.Widget>[];

    for (int i = 0; i < conceptos.length; i++) {
      final item = conceptos[i];

      filas.add(
        pw.Table(
          border: pw.TableBorder(
            left: const pw.BorderSide(color: PdfColors.black, width: 0.65),
            right: const pw.BorderSide(color: PdfColors.black, width: 0.65),
            bottom: const pw.BorderSide(color: PdfColors.black, width: 0.65),
            verticalInside: const pw.BorderSide(
              color: PdfColors.black,
              width: 0.65,
            ),
          ),
          columnWidths: _columnWidths,
          children: [
            pw.TableRow(
              verticalAlignment: pw.TableCellVerticalAlignment.middle,
              children: [
                _celdaConcepto(
                  '${item['numero'] ?? i + 1}.-',
                  align: pw.TextAlign.center,
                  bold: true,
                ),
                _celdaConcepto(
                  item['concepto']?.toString().toUpperCase() ?? '',
                ),
                _celdaConcepto(
                  _cantidadLegible(item['cantidad']),
                  align: pw.TextAlign.center,
                  bold: true,
                ),
                _celdaConcepto(
                  item['unidad']?.toString() ?? '',
                  align: pw.TextAlign.center,
                ),
                _celdaConcepto(
                  _moneda(_precioUnitario(item)),
                  align: pw.TextAlign.right,
                ),
                _celdaConcepto(
                  _moneda(item['total'] ?? 0),
                  align: pw.TextAlign.right,
                  bold: true,
                ),
              ],
            ),
          ],
        ),
      );
    }

    return filas;
  }

  static pw.Widget _celdaEncabezado(String texto) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 5),
      alignment: pw.Alignment.center,
      child: pw.Text(
        texto,
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(fontSize: 7.4, fontWeight: pw.FontWeight.bold),
      ),
    );
  }

  static pw.Widget _celdaConcepto(
    String texto, {
    pw.TextAlign align = pw.TextAlign.left,
    bool bold = false,
  }) {
    final alignment = align == pw.TextAlign.center
        ? pw.Alignment.center
        : align == pw.TextAlign.right
        ? pw.Alignment.centerRight
        : pw.Alignment.centerLeft;

    return pw.Container(
      constraints: const pw.BoxConstraints(minHeight: 34),
      padding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 5),
      alignment: alignment,
      child: pw.Text(
        texto,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: 7.2,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static pw.Widget _bloqueResumenYPie({
    required Configuracion configuracion,
    required double subtotal,
    required double iva,
    required double total,
    required String atencion,
  }) {
    // Una tabla de una sola fila mantiene todo el bloque como una unidad.
    // Si no cabe al final de la página, pasa completo a la siguiente.
    return pw.Table(
      columnWidths: {0: const pw.FlexColumnWidth()},
      children: [
        pw.TableRow(
          children: [
            pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.black, width: 0.65),
              ),
              child: pw.Column(
                children: [
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        flex: 55,
                        child: pw.Container(
                          padding: const pw.EdgeInsets.all(5),
                          alignment: pw.Alignment.centerLeft,
                          child: pw.Text(
                            configuracion.leyenda,
                            style: const pw.TextStyle(fontSize: 6.7),
                          ),
                        ),
                      ),
                      pw.Expanded(
                        flex: 45,
                        child: pw.Column(
                          children: [
                            _filaResumen('SUB. TOTAL', subtotal, bold: false),
                            _filaResumen('I.V.A. *', iva, bold: false),
                            _filaResumen('TOTAL', total, bold: true),
                          ],
                        ),
                      ),
                    ],
                  ),
                  pw.Container(
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(
                        top: pw.BorderSide(color: PdfColors.black, width: 0.65),
                      ),
                    ),
                    child: pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Expanded(
                          child: pw.Container(
                            padding: const pw.EdgeInsets.all(6),
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(
                                  configuracion.empresa,
                                  style: pw.TextStyle(
                                    fontSize: 9,
                                    fontStyle: pw.FontStyle.italic,
                                  ),
                                ),
                                pw.SizedBox(height: 3),
                                pw.Text(
                                  configuracion.responsable1.toUpperCase(),
                                  style: pw.TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                                pw.SizedBox(height: 7),
                                pw.Text(
                                  configuracion.correo,
                                  style: pw.TextStyle(
                                    fontSize: 8,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                                pw.SizedBox(height: 3),
                                pw.Text(
                                  'Cel: ${configuracion.telefono}',
                                  style: pw.TextStyle(
                                    fontSize: 8,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        pw.Container(
                          width: 0.65,
                          height: 78,
                          color: PdfColors.black,
                        ),
                        pw.Expanded(
                          child: pw.Container(
                            padding: const pw.EdgeInsets.all(6),
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(
                                  'Con atención para:',
                                  style: const pw.TextStyle(fontSize: 8.5),
                                ),
                                pw.SizedBox(height: 12),
                                pw.Center(
                                  child: pw.Text(
                                    atencion.toUpperCase(),
                                    textAlign: pw.TextAlign.center,
                                    style: const pw.TextStyle(fontSize: 8.5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _filaResumen(
    String etiqueta,
    double importe, {
    required bool bold,
  }) {
    return pw.Container(
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          left: pw.BorderSide(color: PdfColors.black, width: 0.65),
          bottom: pw.BorderSide(color: PdfColors.black, width: 0.65),
        ),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 5,
              ),
              alignment: pw.Alignment.center,
              child: pw.Text(
                etiqueta,
                style: pw.TextStyle(
                  fontSize: 8.5,
                  fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                ),
              ),
            ),
          ),
          pw.Container(width: 0.65, height: 22, color: PdfColors.black),
          pw.Expanded(
            child: pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 5,
              ),
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                _moneda(importe),
                style: pw.TextStyle(
                  fontSize: 8.5,
                  fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _piePagina({
    required int paginaActual,
    required int totalPaginas,
  }) {
    final hayContinuacion = paginaActual < totalPaginas;

    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 8),
      padding: const pw.EdgeInsets.only(top: 5),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: PdfColors.grey600, width: 0.5),
        ),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: pw.Text(
              hayContinuacion ? 'CONTINÚA EN LA SIGUIENTE PÁGINA' : '',
              style: pw.TextStyle(
                fontSize: 7.5,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.Text(
            'PÁGINA $paginaActual DE $totalPaginas',
            style: const pw.TextStyle(fontSize: 7.5),
          ),
        ],
      ),
    );
  }

  static String _cantidadLegible(dynamic value) {
    final numero = double.tryParse(value.toString());

    if (numero == null) {
      return value?.toString() ?? '';
    }

    if (numero == numero.roundToDouble()) {
      return numero.toInt().toString();
    }

    return numero
        .toStringAsFixed(4)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  static double _precioUnitario(Map<String, dynamic> item) {
    final value = item['precio_unitario'] ?? item['precio'] ?? 0;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString()) ?? 0;
  }

  static String _moneda(dynamic value) {
    final numero = value is num
        ? value.toDouble()
        : double.tryParse(value.toString()) ?? 0;

    final partes = numero.toStringAsFixed(2).split('.');
    final entero = partes[0];
    final decimales = partes[1];

    final buffer = StringBuffer();

    for (int i = 0; i < entero.length; i++) {
      final restante = entero.length - i;
      buffer.write(entero[i]);

      if (restante > 1 && restante % 3 == 1) {
        buffer.write(',');
      }
    }

    return '\$ ${buffer.toString()}.$decimales';
  }

  static String _fechaActual() {
    final now = DateTime.now();

    return '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/'
        '${now.year}';
  }

  static String _formatearFecha(String fecha) {
    const meses = [
      'ENERO',
      'FEBRERO',
      'MARZO',
      'ABRIL',
      'MAYO',
      'JUNIO',
      'JULIO',
      'AGOSTO',
      'SEPTIEMBRE',
      'OCTUBRE',
      'NOVIEMBRE',
      'DICIEMBRE',
    ];

    DateTime? parsed;
    final normalizada = fecha.trim();

    final slash = RegExp(
      r'^(\d{1,2})/(\d{1,2})/(\d{4})$',
    ).firstMatch(normalizada);

    if (slash != null) {
      parsed = DateTime(
        int.parse(slash.group(3)!),
        int.parse(slash.group(2)!),
        int.parse(slash.group(1)!),
      );
    }

    final dash = RegExp(
      r'^(\d{1,2})-(\d{1,2})-(\d{4})$',
    ).firstMatch(normalizada);

    if (parsed == null && dash != null) {
      parsed = DateTime(
        int.parse(dash.group(3)!),
        int.parse(dash.group(2)!),
        int.parse(dash.group(1)!),
      );
    }

    final iso = RegExp(
      r'^(\d{4})-(\d{1,2})-(\d{1,2})$',
    ).firstMatch(normalizada);

    if (parsed == null && iso != null) {
      parsed = DateTime(
        int.parse(iso.group(1)!),
        int.parse(iso.group(2)!),
        int.parse(iso.group(3)!),
      );
    }

    if (parsed == null) {
      return normalizada.toUpperCase();
    }

    return '${parsed.day.toString().padLeft(2, '0')}/'
        '${meses[parsed.month - 1]}/'
        '${parsed.year}';
  }
}

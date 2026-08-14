import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../services/pdf_service.dart';

class VistaPreviaScreen extends StatelessWidget {
  final String folio;
  final String cliente;
  final String obra;
  final String lugar;
  final String atencion;
  final List<Map<String, dynamic>> conceptos;
  final double subtotal;
  final double iva;
  final double total;

  const VistaPreviaScreen({
    super.key,
    required this.folio,
    required this.cliente,
    required this.obra,
    required this.lugar,
    required this.atencion,
    required this.conceptos,
    required this.subtotal,
    required this.iva,
    required this.total,
  });

  String _limpiarNombre(String texto) {
    final limpio = texto
        .trim()
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');

    return limpio.isEmpty ? 'PRESUPUESTO' : limpio;
  }

  String _nombrePdf() {
    final folioSeguro = _limpiarNombre(folio);
    final obraSegura = _limpiarNombre(obra);

    return '${folioSeguro}_$obraSegura.pdf';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          folio.trim().isEmpty
              ? 'Vista previa'
              : 'Vista previa · $folio',
        ),
      ),
      body: PdfPreview(
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        pdfFileName: _nombrePdf(),
        build: (format) {
          return PdfService.generarPdf(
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
        },
      ),
    );
  }
}

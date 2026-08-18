import 'package:flutter/material.dart';
import 'vista_previa_screen.dart';
import '../models/concepto.dart';
import '../models/configuracion.dart';
import '../models/presupuesto.dart';
import '../services/database_service.dart';
import '../services/excel_service.dart';

class NuevoPresupuestoScreen extends StatefulWidget {
  final Presupuesto? presupuesto;
  final bool duplicar;
  final bool desdeHistorial;

  const NuevoPresupuestoScreen({
    super.key,
    this.presupuesto,
    this.duplicar = false,
    this.desdeHistorial = false,
  });

  @override
  State<NuevoPresupuestoScreen> createState() => _NuevoPresupuestoScreenState();
}

class _NuevoPresupuestoScreenState extends State<NuevoPresupuestoScreen> {
  final clienteController = TextEditingController();
  final obraController = TextEditingController();
  final lugarController = TextEditingController();
  final atencionController = TextEditingController();

  final conceptoController = TextEditingController();
  final cantidadController = TextEditingController();
  final precioController = TextEditingController();

  String unidadSeleccionada = 'PZA';

  final List<Map<String, dynamic>> conceptos = [];
  int? indiceEdicion;

  Presupuesto? _presupuestoActual;
  bool _hayCambios = false;
  bool _revisionAplicadaEnEstaApertura = false;
  Configuracion _configuracion = Configuracion.defaults();

  @override
  void initState() {
    super.initState();
    _cargarConfiguracion();

    final presupuesto = widget.presupuesto;

    if (widget.duplicar) {
      _presupuestoActual = null;
      _hayCambios = true;
    } else {
      _presupuestoActual = presupuesto;
      _hayCambios = presupuesto == null;
    }

    if (presupuesto != null) {
      clienteController.text = presupuesto.cliente;
      obraController.text = presupuesto.obra;
      lugarController.text = presupuesto.lugar;
      atencionController.text = presupuesto.atencion;

      conceptos.addAll(
        presupuesto.conceptos.map(
          (concepto) => {
            'concepto': concepto.concepto,
            'cantidad': concepto.cantidad,
            'unidad': concepto.unidad,
            'precio': concepto.precioUnitario,
            'total': concepto.total,
          },
        ),
      );
    }
  }

  Future<void> _cargarConfiguracion() async {
    final configuracion = await DatabaseService.instance.obtenerConfiguracion();

    if (!mounted) return;

    setState(() {
      _configuracion = configuracion;
    });
  }

  String _ivaTexto() {
    final valor = _configuracion.ivaPorcentaje;

    if (valor == valor.roundToDouble()) {
      return valor.toInt().toString();
    }

    return valor.toStringAsFixed(2);
  }

  void _marcarCambios() {
    _hayCambios = true;
  }

  Future<Presupuesto?> _guardarCambios() async {
    if (conceptos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes agregar al menos un concepto.')),
      );

      return null;
    }

    final listaConceptos = conceptos.map((item) {
      return Concepto(
        concepto: item['concepto'],
        cantidad: item['cantidad'],
        unidad: item['unidad'],
        precioUnitario: item['precio'],
        total: item['total'],
      );
    }).toList();

    final base = Presupuesto(
      id: _presupuestoActual?.id,
      cliente: clienteController.text.trim(),
      obra: obraController.text.trim(),
      lugar: lugarController.text.trim(),
      atencion: atencionController.text.trim(),
      folio: _presupuestoActual?.folio,
      version: _presupuestoActual?.version ?? 0,
      fecha: _presupuestoActual?.fecha ?? DateTime.now(),
      subtotal: subtotal,
      iva: iva,
      total: total,
      conceptos: listaConceptos,
    );

    Presupuesto guardado;

    if (_presupuestoActual?.id == null) {
      guardado = await DatabaseService.instance.guardarPresupuesto(base);
    } else if (_hayCambios) {
      final incrementarVersion =
          widget.desdeHistorial && !_revisionAplicadaEnEstaApertura;

      guardado = await DatabaseService.instance.actualizarPresupuesto(
        base,
        incrementarVersion: incrementarVersion,
      );

      if (incrementarVersion) {
        _revisionAplicadaEnEstaApertura = true;
      }
    } else {
      guardado = base;
    }

    _presupuestoActual = guardado;
    _hayCambios = false;

    return guardado;
  }

  void agregarConcepto() {
    final concepto = conceptoController.text.trim();

    final cantidad = double.tryParse(cantidadController.text);

    final precio = double.tryParse(precioController.text);

    if (concepto.isEmpty ||
        cantidad == null ||
        precio == null ||
        cantidad <= 0 ||
        precio <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Completa correctamente los datos del concepto.'),
        ),
      );

      return;
    }

    final nuevoConcepto = {
      'concepto': concepto,
      'cantidad': cantidad,
      'unidad': unidadSeleccionada,
      'precio': precio,
      'total': cantidad * precio,
    };

    setState(() {
      if (indiceEdicion == null) {
        conceptos.add(nuevoConcepto);
      } else {
        conceptos[indiceEdicion!] = nuevoConcepto;
        indiceEdicion = null;
      }

      unidadSeleccionada = 'PZA';
      _marcarCambios();
    });

    conceptoController.clear();
    cantidadController.clear();
    precioController.clear();
  }

  void editarConcepto(int indice) {
    final concepto = conceptos[indice];

    conceptoController.text = concepto['concepto'];
    cantidadController.text = concepto['cantidad'].toString();
    precioController.text = concepto['precio'].toString();

    setState(() {
      unidadSeleccionada = concepto['unidad'];
      indiceEdicion = indice;
      _marcarCambios();
    });
  }

  void eliminarConcepto(int indice) {
    setState(() {
      conceptos.removeAt(indice);

      if (indiceEdicion == indice) {
        indiceEdicion = null;

        conceptoController.clear();
        cantidadController.clear();
        precioController.clear();
        unidadSeleccionada = 'PZA';
      }

      _marcarCambios();
    });
  }

  double get subtotal {
    return conceptos.fold(0, (suma, item) => suma + (item['total'] as double));
  }

  double get iva => subtotal * (_configuracion.ivaPorcentaje / 100);

  double get total => subtotal + iva;

  Future<void> _exportarExcel() async {
    final presupuestoGuardado = await _guardarCambios();

    if (presupuestoGuardado == null || !mounted) {
      return;
    }

    try {
      final rutaArchivo = await ExcelService.guardarExcelEnDescargas(
        folio: presupuestoGuardado.folio ?? '',
        cliente: clienteController.text.trim(),
        obra: obraController.text.trim(),
        lugar: lugarController.text.trim(),
        atencion: atencionController.text.trim(),
        conceptos: conceptos,
        subtotal: subtotal,
        iva: iva,
        total: total,
      );

      if (!mounted) return;

      final accion = await showDialog<String>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle_outline),
                SizedBox(width: 10),
                Expanded(child: Text('Excel guardado correctamente')),
              ],
            ),
            content: Text('El archivo se guardó en:\n\n$rutaArchivo'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, 'aceptar');
                },
                child: const Text('Aceptar'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(dialogContext, 'abrir');
                },
                icon: const Icon(Icons.open_in_new),
                label: const Text('Abrir con...'),
              ),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(dialogContext, 'compartir');
                },
                icon: const Icon(Icons.share_outlined),
                label: const Text('Compartir'),
              ),
            ],
          );
        },
      );

      if (accion == 'abrir') {
        await ExcelService.abrirExcel(rutaArchivo: rutaArchivo);
      } else if (accion == 'compartir') {
        await ExcelService.compartirExcelGuardado(
          rutaArchivo: rutaArchivo,
          folio: presupuestoGuardado.folio ?? '',
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No fue posible guardar el Excel:\n$error')),
      );
    }
  }

  Future<void> guardarPresupuesto() async {
    final guardado = await _guardarCambios();

    if (guardado == null || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Presupuesto ${guardado.folio ?? ''} guardado correctamente.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.duplicar
              ? 'Duplicar presupuesto'
              : _presupuestoActual?.folio == null
              ? 'Nuevo presupuesto'
              : 'Editar ${_presupuestoActual!.folio}',
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.duplicar) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.copy_outlined),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Estás creando un presupuesto nuevo a partir de otro. '
                          'Puedes cambiar cliente, obra, lugar, atención o conceptos. '
                          'Al abrir la vista previa recibirá un folio nuevo.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              const Text(
                'Datos del presupuesto',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: clienteController,
                onChanged: (_) => _marcarCambios(),
                decoration: const InputDecoration(labelText: 'Cliente'),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: obraController,
                onChanged: (_) => _marcarCambios(),
                decoration: const InputDecoration(labelText: 'Obra'),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: lugarController,
                onChanged: (_) => _marcarCambios(),
                decoration: const InputDecoration(labelText: 'Lugar'),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: atencionController,
                onChanged: (_) => _marcarCambios(),
                decoration: const InputDecoration(labelText: 'Dirigido a'),
              ),

              const SizedBox(height: 30),

              const Text(
                'Agregar concepto',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: conceptoController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Concepto',
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: cantidadController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Cantidad'),
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                initialValue: unidadSeleccionada,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Unidad'),
                items: const [
                  DropdownMenuItem(value: 'PZA', child: Text('Pieza (PZA)')),
                  DropdownMenuItem(
                    value: 'ML',
                    child: Text('Metro lineal (ML)'),
                  ),
                  DropdownMenuItem(
                    value: 'M2',
                    child: Text('Metro cuadrado (M2)'),
                  ),
                  DropdownMenuItem(
                    value: 'SERV',
                    child: Text('Servicio (SERV)'),
                  ),
                ],
                onChanged: (valor) {
                  setState(() {
                    unidadSeleccionada = valor!;
                    _marcarCambios();
                  });
                },
              ),

              const SizedBox(height: 12),

              TextField(
                controller: precioController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Precio unitario',
                  prefixText: '\$ ',
                ),
              ),

              const SizedBox(height: 18),

              FilledButton.icon(
                onPressed: agregarConcepto,
                icon: Icon(indiceEdicion == null ? Icons.add : Icons.save),
                label: Text(
                  indiceEdicion == null
                      ? 'Agregar concepto'
                      : 'Guardar cambios',
                ),
              ),

              const SizedBox(height: 30),

              if (conceptos.isNotEmpty) ...[
                const Text(
                  'Conceptos',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 25),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFD9D9D9)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Expanded(child: Text('Subtotal')),
                          Flexible(
                            child: Text(
                              '\$${subtotal.toStringAsFixed(2)}',
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(child: Text('IVA (${_ivaTexto()}%)')),
                          Flexible(
                            child: Text(
                              '\$${iva.toStringAsFixed(2)}',
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),

                      const Divider(height: 24),

                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'TOTAL',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                          ),
                          Flexible(
                            child: Text(
                              '\$${total.toStringAsFixed(2)}',
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                const SizedBox(height: 10),

                ...conceptos.asMap().entries.map((entrada) {
                  final indice = entrada.key;
                  final concepto = entrada.value;

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('${indice + 1}. ${concepto['concepto']}'),
                          const SizedBox(height: 6),
                          Text(
                            '${concepto['cantidad']} '
                            '${concepto['unidad']}'
                            '  •  \$${concepto['precio'].toStringAsFixed(2)}',
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            alignment: WrapAlignment.end,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 4,
                            runSpacing: 4,
                            children: [
                              Text(
                                '\$${concepto['total'].toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined),
                                tooltip: 'Editar',
                                onPressed: () {
                                  editarConcepto(indice);
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                tooltip: 'Eliminar',
                                onPressed: () {
                                  eliminarConcepto(indice);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
              const SizedBox(height: 25),

              FilledButton.icon(
                onPressed: conceptos.isEmpty
                    ? null
                    : () async {
                        final presupuestoGuardado = await _guardarCambios();

                        if (presupuestoGuardado == null) {
                          return;
                        }

                        if (!context.mounted) return;

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VistaPreviaScreen(
                              folio: presupuestoGuardado.folio ?? '',
                              cliente: clienteController.text.trim(),
                              obra: obraController.text.trim(),
                              lugar: lugarController.text.trim(),
                              atencion: atencionController.text.trim(),
                              conceptos: conceptos,
                              subtotal: subtotal,
                              iva: iva,
                              total: total,
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('Vista previa PDF'),
              ),
              const SizedBox(height: 12),

              FilledButton.icon(
                onPressed: conceptos.isEmpty ? null : _exportarExcel,
                icon: const Icon(Icons.table_chart_outlined),
                label: const Text('Exportar Excel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

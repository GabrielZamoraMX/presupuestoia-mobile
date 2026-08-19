import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/configuracion.dart';
import '../services/database_service.dart';

class ConfiguracionScreen extends StatefulWidget {
  const ConfiguracionScreen({super.key});

  @override
  State<ConfiguracionScreen> createState() => _ConfiguracionScreenState();
}

class _ConfiguracionScreenState extends State<ConfiguracionScreen> {
  final empresaController = TextEditingController();
  final responsable1Controller = TextEditingController();
  final responsable2Controller = TextEditingController();
  final rfcController = TextEditingController();
  final direccionController = TextEditingController();
  final correoController = TextEditingController();
  final telefonoController = TextEditingController();
  final ivaController = TextEditingController();
  final leyendaController = TextEditingController();
  final prefijoController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  bool cargando = true;
  String _logoPath = '';

  @override
  void initState() {
    super.initState();
    _cargarConfiguracion();
  }

  Future<void> _cargarConfiguracion() async {
    final configuracion = await DatabaseService.instance.obtenerConfiguracion();

    if (!mounted) return;

    empresaController.text = configuracion.empresa;
    responsable1Controller.text = configuracion.responsable1;
    responsable2Controller.text = configuracion.responsable2;
    rfcController.text = configuracion.rfc;
    direccionController.text = configuracion.direccion;
    correoController.text = configuracion.correo;
    telefonoController.text = configuracion.telefono;
    ivaController.text = configuracion.ivaPorcentaje.toStringAsFixed(2);
    leyendaController.text = configuracion.leyenda;
    prefijoController.text = configuracion.prefijoFolio;

    setState(() {
      _logoPath = configuracion.logoPath;
      cargando = false;
    });
  }

  Future<void> _seleccionarLogo() async {
    final imagen = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );

    if (imagen == null) return;

    final directorio = await getApplicationDocumentsDirectory();
    final extension = p.extension(imagen.path).isEmpty
        ? '.jpg'
        : p.extension(imagen.path).toLowerCase();
    final destino = p.join(directorio.path, 'logo_empresa$extension');

    // El logo se copia al almacenamiento privado de la app para que no dependa
    // de una ruta temporal de la galería.
    final archivoGuardado = await File(imagen.path).copy(destino);

    if (!mounted) return;

    setState(() {
      _logoPath = archivoGuardado.path;
    });
  }

  Future<void> _quitarLogo() async {
    if (_logoPath.isNotEmpty) {
      final archivo = File(_logoPath);
      if (await archivo.exists()) {
        await archivo.delete();
      }
    }

    if (!mounted) return;

    setState(() {
      _logoPath = '';
    });
  }

  Future<void> _guardar() async {
    final iva = double.tryParse(
      ivaController.text.replaceAll(',', '.').trim(),
    );

    final prefijo = prefijoController.text.trim().toUpperCase();
    final prefijoValido = RegExp(r'^[A-Z]{3}$').hasMatch(prefijo);

    if (empresaController.text.trim().isEmpty ||
        iva == null ||
        iva < 0 ||
        iva > 100 ||
        !prefijoValido) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Revisa el nombre de la empresa, el IVA y el prefijo de folio. '
            'El prefijo debe tener exactamente 3 letras.',
          ),
        ),
      );
      return;
    }

    final configuracion = Configuracion(
      empresa: empresaController.text.trim(),
      responsable1: responsable1Controller.text.trim(),
      responsable2: responsable2Controller.text.trim(),
      rfc: rfcController.text.trim(),
      direccion: direccionController.text.trim(),
      correo: correoController.text.trim(),
      telefono: telefonoController.text.trim(),
      ivaPorcentaje: iva,
      leyenda: leyendaController.text.trim(),
      logoPath: _logoPath,
      prefijoFolio: prefijo,
    );

    await DatabaseService.instance.guardarConfiguracion(configuracion);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Configuración guardada correctamente.')),
    );
  }

  Future<void> _restaurar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Restaurar configuración'),
          content: const Text(
            '¿Deseas borrar los datos personalizados y volver a la '
            'configuración inicial de PresupuestoIA?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Restaurar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    await _quitarLogo();
    await DatabaseService.instance.restaurarConfiguracion();
    await _cargarConfiguracion();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Configuración restaurada.')),
    );
  }

  @override
  void dispose() {
    empresaController.dispose();
    responsable1Controller.dispose();
    responsable2Controller.dispose();
    rfcController.dispose();
    direccionController.dispose();
    correoController.dispose();
    telefonoController.dispose();
    ivaController.dispose();
    leyendaController.dispose();
    prefijoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Identidad del negocio',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 15),
                    Container(
                      constraints: const BoxConstraints(minHeight: 150),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          if (_logoPath.isNotEmpty && File(_logoPath).existsSync())
                            Image.file(
                              File(_logoPath),
                              height: 120,
                              fit: BoxFit.contain,
                            )
                          else
                            const SizedBox(
                              height: 100,
                              child: Center(
                                child: Icon(Icons.image_outlined, size: 54),
                              ),
                            ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              FilledButton.icon(
                                onPressed: _seleccionarLogo,
                                icon: const Icon(Icons.photo_library_outlined),
                                label: Text(
                                  _logoPath.isEmpty ? 'Elegir logo' : 'Cambiar logo',
                                ),
                              ),
                              if (_logoPath.isNotEmpty)
                                OutlinedButton.icon(
                                  onPressed: _quitarLogo,
                                  icon: const Icon(Icons.delete_outline),
                                  label: const Text('Quitar logo'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: empresaController,
                      decoration: const InputDecoration(labelText: 'Empresa'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: responsable1Controller,
                      decoration: const InputDecoration(labelText: 'Responsable 1'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: responsable2Controller,
                      decoration: const InputDecoration(labelText: 'Responsable 2'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: rfcController,
                      decoration: const InputDecoration(labelText: 'RFC'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: direccionController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Dirección',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: correoController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Correo'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: telefonoController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Teléfono'),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Presupuestos',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: prefijoController,
                      maxLength: 3,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Prefijo de folio',
                        hintText: 'Ej. ABC',
                        helperText: 'Exactamente 3 letras. Ejemplo: ABC-0001',
                        counterText: '',
                      ),
                      onChanged: (valor) {
                        final mayusculas = valor.toUpperCase().replaceAll(
                          RegExp(r'[^A-Z]'),
                          '',
                        );
                        if (mayusculas != valor) {
                          prefijoController.value = TextEditingValue(
                            text: mayusculas.substring(
                              0,
                              mayusculas.length > 3 ? 3 : mayusculas.length,
                            ),
                            selection: TextSelection.collapsed(
                              offset: mayusculas.length > 3 ? 3 : mayusculas.length,
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: ivaController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'IVA (%)',
                        suffixText: '%',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: leyendaController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Leyenda inferior del presupuesto',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 30),
                    FilledButton.icon(
                      onPressed: _guardar,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Guardar configuración'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _restaurar,
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('Restaurar configuración inicial'),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }
}

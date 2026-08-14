import 'package:flutter/material.dart';

import '../models/configuracion.dart';
import '../services/database_service.dart';

class ConfiguracionScreen extends StatefulWidget {
  const ConfiguracionScreen({super.key});

  @override
  State<ConfiguracionScreen> createState() =>
      _ConfiguracionScreenState();
}

class _ConfiguracionScreenState
    extends State<ConfiguracionScreen> {
  final empresaController = TextEditingController();
  final responsable1Controller = TextEditingController();
  final responsable2Controller = TextEditingController();
  final rfcController = TextEditingController();
  final direccionController = TextEditingController();
  final correoController = TextEditingController();
  final telefonoController = TextEditingController();
  final ivaController = TextEditingController();
  final leyendaController = TextEditingController();

  bool cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarConfiguracion();
  }

  Future<void> _cargarConfiguracion() async {
    final configuracion =
        await DatabaseService.instance.obtenerConfiguracion();

    if (!mounted) return;

    empresaController.text = configuracion.empresa;
    responsable1Controller.text = configuracion.responsable1;
    responsable2Controller.text = configuracion.responsable2;
    rfcController.text = configuracion.rfc;
    direccionController.text = configuracion.direccion;
    correoController.text = configuracion.correo;
    telefonoController.text = configuracion.telefono;
    ivaController.text =
        configuracion.ivaPorcentaje.toStringAsFixed(2);
    leyendaController.text = configuracion.leyenda;

    setState(() {
      cargando = false;
    });
  }

  Future<void> _guardar() async {
    final iva = double.tryParse(
      ivaController.text.replaceAll(',', '.').trim(),
    );

    if (empresaController.text.trim().isEmpty ||
        iva == null ||
        iva < 0 ||
        iva > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Revisa el nombre de la empresa y el porcentaje de IVA.',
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
    );

    await DatabaseService.instance.guardarConfiguracion(
      configuracion,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Configuración guardada correctamente.',
        ),
      ),
    );
  }

  Future<void> _restaurar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Restaurar configuración'),
          content: const Text(
            '¿Deseas restaurar los datos originales de Carpintería ROAL?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Restaurar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    await DatabaseService.instance.restaurarConfiguracion();

    await _cargarConfiguracion();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Configuración restaurada.'),
      ),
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
      ),
      body: cargando
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Datos de la empresa',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: empresaController,
                      decoration: const InputDecoration(
                        labelText: 'Empresa',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: responsable1Controller,
                      decoration: const InputDecoration(
                        labelText: 'Responsable 1',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: responsable2Controller,
                      decoration: const InputDecoration(
                        labelText: 'Responsable 2',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: rfcController,
                      decoration: const InputDecoration(
                        labelText: 'RFC',
                      ),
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
                      keyboardType:
                          TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Correo',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: telefonoController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Teléfono',
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Presupuestos',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: ivaController,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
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
                        labelText:
                            'Leyenda inferior del presupuesto',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 30),
                    FilledButton.icon(
                      onPressed: _guardar,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text(
                        'Guardar configuración',
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _restaurar,
                      icon: const Icon(Icons.restart_alt),
                      label: const Text(
                        'Restaurar valores originales',
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'El logotipo continúa usando assets/images/logoROAL.jpeg. '
                      'Más adelante podemos permitir cambiarlo desde esta pantalla.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

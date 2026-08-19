import 'dart:io';

import 'package:flutter/material.dart';

import '../models/configuracion.dart';
import '../services/database_service.dart';
import 'acerca_de_screen.dart';
import 'configuracion_screen.dart';
import 'historial_screen.dart';
import 'nuevo_presupuesto_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Configuracion _configuracion = Configuracion.defaults();

  @override
  void initState() {
    super.initState();
    _cargarConfiguracion();
  }

  Future<void> _cargarConfiguracion() async {
    final configuracion = await DatabaseService.instance.obtenerConfiguracion();
    if (!mounted) return;
    setState(() => _configuracion = configuracion);
  }

  Future<void> _abrirConfiguracion() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ConfiguracionScreen()),
    );
    await _cargarConfiguracion();
  }

  @override
  Widget build(BuildContext context) {
    final logo = _configuracion.logoPath.isNotEmpty
        ? File(_configuracion.logoPath)
        : null;
    final hayLogo = logo != null && logo.existsSync();
    final empresa = _configuracion.empresa.trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'PresupuestoIA',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final anchoLogo = constraints.maxWidth < 380 ? 170.0 : 220.0;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 18),
                    Center(
                      child: hayLogo
                          ? Image.file(
                              logo,
                              width: anchoLogo,
                              height: 150,
                              fit: BoxFit.contain,
                            )
                          : Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: const Icon(
                                Icons.description_outlined,
                                size: 58,
                              ),
                            ),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'PresupuestoIA',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      empresa.isEmpty ? 'Configura los datos de tu negocio' : empresa,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15),
                    ),
                    const SizedBox(height: 32),
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NuevoPresupuestoScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Nuevo presupuesto'),
                    ),
                    const SizedBox(height: 15),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const HistorialScreen()),
                        );
                      },
                      icon: const Icon(Icons.history),
                      label: const Text('Historial'),
                    ),
                    const SizedBox(height: 15),
                    OutlinedButton.icon(
                      onPressed: _abrirConfiguracion,
                      icon: const Icon(Icons.settings),
                      label: const Text('Configuración'),
                    ),
                    const SizedBox(height: 15),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AcercaDeScreen()),
                        );
                      },
                      icon: const Icon(Icons.info_outline),
                      label: const Text('Acerca de'),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

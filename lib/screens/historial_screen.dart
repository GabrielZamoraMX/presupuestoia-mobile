import 'package:flutter/material.dart';

import '../models/presupuesto.dart';
import '../services/database_service.dart';
import 'nuevo_presupuesto_screen.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  late Future<List<Presupuesto>> _presupuestosFuture;
  final TextEditingController busquedaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarPresupuestos();
  }

  @override
  void dispose() {
    busquedaController.dispose();
    super.dispose();
  }

  void _cargarPresupuestos() {
    _presupuestosFuture = DatabaseService.instance.obtenerPresupuestos();
  }

  Future<void> _actualizar() async {
    setState(() {
      _cargarPresupuestos();
    });
  }

  Future<void> _buscar(String texto) async {
    setState(() {
      if (texto.trim().isEmpty) {
        _cargarPresupuestos();
      } else {
        _presupuestosFuture = DatabaseService.instance.buscarPresupuestos(
          texto,
        );
      }
    });
  }

  Future<void> _eliminarPresupuesto(Presupuesto presupuesto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Eliminar presupuesto'),
          content: Text(
            '¿Seguro que deseas eliminar el presupuesto de '
            '${presupuesto.cliente}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;
    if (presupuesto.id == null) return;

    await DatabaseService.instance.eliminarPresupuesto(presupuesto.id!);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Presupuesto eliminado correctamente.')),
    );

    setState(() {
      _cargarPresupuestos();
    });
  }

  Future<void> _abrirPresupuesto(Presupuesto presupuesto) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NuevoPresupuestoScreen(presupuesto: presupuesto),
      ),
    );

    if (!mounted) return;

    setState(() {
      _cargarPresupuestos();
    });
  }

  Future<void> _duplicarPresupuesto(Presupuesto presupuesto) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            NuevoPresupuestoScreen(presupuesto: presupuesto, duplicar: true),
      ),
    );

    if (!mounted) return;

    setState(() {
      _cargarPresupuestos();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historial')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: busquedaController,
              decoration: InputDecoration(
                hintText: 'Buscar por cliente, obra o folio',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    busquedaController.clear();
                    _buscar('');
                  },
                ),
              ),
              onChanged: _buscar,
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Presupuesto>>(
              future: _presupuestosFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error al cargar presupuestos:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                final presupuestos = snapshot.data ?? [];

                if (presupuestos.isEmpty) {
                  return const Center(
                    child: Text('Todavía no hay presupuestos guardados.'),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _actualizar,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: presupuestos.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final presupuesto = presupuestos[index];

                      return Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.description_outlined),
                          ),
                          title: Text(
                            presupuesto.cliente,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${presupuesto.folio ?? 'Sin folio'}\n'
                            '${presupuesto.obra}\n'
                            '${_formatearFecha(presupuesto.fecha)}',
                          ),
                          trailing: PopupMenuButton<String>(
                            tooltip: 'Más opciones',
                            icon: const Icon(Icons.more_vert),
                            onSelected: (opcion) {
                              if (opcion == 'duplicar') {
                                _duplicarPresupuesto(presupuesto);
                              } else if (opcion == 'eliminar') {
                                _eliminarPresupuesto(presupuesto);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem<String>(
                                value: 'duplicar',
                                child: Row(
                                  children: [
                                    Icon(Icons.copy_outlined),
                                    SizedBox(width: 10),
                                    Text('Duplicar'),
                                  ],
                                ),
                              ),
                              PopupMenuItem<String>(
                                value: 'eliminar',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete_outline),
                                    SizedBox(width: 10),
                                    Text('Eliminar'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          onTap: () {
                            _abrirPresupuesto(presupuesto);
                          },
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}/'
        '${fecha.month.toString().padLeft(2, '0')}/'
        '${fecha.year}';
  }
}

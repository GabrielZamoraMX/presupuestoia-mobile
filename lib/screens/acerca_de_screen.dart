import 'package:flutter/material.dart';

import 'onboarding_screen.dart';

class AcercaDeScreen extends StatelessWidget {
  const AcercaDeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.description_outlined, size: 58),
              ),
              const SizedBox(height: 25),
              const Text(
                'PresupuestoIA',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Versión 1.1 Beta',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 35),
              const Text(
                'Para mi padre.',
                style: TextStyle(
                  fontSize: 20,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 35),
              const Divider(),
              const SizedBox(height: 20),
              const Text(
                'PresupuestoIA es una herramienta para facilitar la elaboración, '
                'edición y administración de presupuestos.\n\n'
                'Permite generar documentos en formato PDF y Excel, mantener un '
                'historial organizado y personalizar los datos e identidad del negocio.',
                style: TextStyle(fontSize: 16, height: 1.5),
                textAlign: TextAlign.justify,
              ),
              const SizedBox(height: 35),
              const Divider(),
              const SizedBox(height: 20),
              const ListTile(
                leading: Icon(Icons.person_outline),
                title: Text('Desarrollado por'),
                subtitle: Text('Gabriel Alba Zamora'),
              ),
              const ListTile(
                leading: Icon(Icons.code),
                title: Text('Tecnologías'),
                subtitle: Text('Flutter\nDart\nSQLite\nPDF\nExcel'),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                icon: const Icon(Icons.help_outline),
                label: const Text('Ver tutorial'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const OnboardingScreen(
                        mostrarComoAyuda: true,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.description_outlined),
                label: const Text('Licencias de software'),
                onPressed: () {
                  showLicensePage(
                    context: context,
                    applicationName: 'PresupuestoIA',
                    applicationVersion: '1.1 Beta',
                    applicationLegalese: '© 2026 Gabriel Alba Zamora',
                  );
                },
              ),
              const SizedBox(height: 40),
              Text(
                'Gracias por utilizar PresupuestoIA.',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 15),
              ),
              const SizedBox(height: 15),
              Text(
                '© 2026 Gabriel Alba Zamora',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}

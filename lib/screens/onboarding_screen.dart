import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final bool mostrarComoAyuda;

  const OnboardingScreen({super.key, this.mostrarComoAyuda = false});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const String _tutorialVistoKey = 'tutorial_visto';

  final PageController _pageController = PageController();
  int _paginaActual = 0;

  late final List<_TutorialPagina> _paginas = [
    const _TutorialPagina(
      titulo: 'Bienvenido a PresupuestoIA',
      descripcion:
          'Desde la pantalla principal puedes crear presupuestos, consultar el historial, configurar tu negocio y volver a consultar la ayuda.',
      asset: 'assets/tutorial/01_inicio.png',
      puntos: [
        _TutorialPunto(
          icono: Icons.add_circle_outline,
          titulo: 'Nuevo presupuesto',
          texto: 'Inicia la captura de un presupuesto desde cero.',
        ),
        _TutorialPunto(
          icono: Icons.history,
          titulo: 'Historial',
          texto:
              'Consulta, busca, edita, duplica o elimina presupuestos guardados.',
        ),
        _TutorialPunto(
          icono: Icons.settings_outlined,
          titulo: 'Configuración',
          texto: 'Personaliza los datos e identidad de tu negocio.',
        ),
      ],
    ),
    const _TutorialPagina(
      titulo: 'Configura la identidad de tu negocio',
      descripcion:
          'Estos datos se utilizarán en los documentos que genera la aplicación.',
      asset: 'assets/tutorial/02_configuracion_datos.png',
      puntos: [
        _TutorialPunto(
          icono: Icons.image_outlined,
          titulo: 'Elige tu logo',
          texto: 'Selecciona una imagen desde la galería del teléfono.',
        ),
        _TutorialPunto(
          icono: Icons.business_outlined,
          titulo: 'Datos de empresa',
          texto:
              'Captura empresa, responsables, RFC, dirección, correo y teléfono según lo necesites.',
        ),
      ],
    ),
    const _TutorialPagina(
      titulo: 'Personaliza tus presupuestos',
      descripcion:
          'En la parte inferior de Configuración defines la numeración y los datos generales de tus documentos.',
      asset: 'assets/tutorial/03_configuracion_presupuesto.png',
      puntos: [
        _TutorialPunto(
          icono: Icons.tag,
          titulo: 'Prefijo de folio',
          texto:
              'Usa exactamente 3 letras. Por ejemplo, PRE generará folios como PRE-0001.',
        ),
        _TutorialPunto(
          icono: Icons.percent,
          titulo: 'IVA',
          texto: 'Define el porcentaje que se aplicará automáticamente.',
        ),
        _TutorialPunto(
          icono: Icons.notes_outlined,
          titulo: 'Leyenda inferior',
          texto: 'Agrega una nota general que aparecerá en tus presupuestos.',
        ),
        _TutorialPunto(
          icono: Icons.save_outlined,
          titulo: 'Guardar configuración',
          texto:
              'Guarda los cambios antes de regresar a la pantalla principal.',
        ),
      ],
    ),
    const _TutorialPagina(
      titulo: 'Crea un presupuesto',
      descripcion:
          'Primero captura los datos generales y después agrega cada concepto del trabajo.',
      asset: 'assets/tutorial/04_nuevo_presupuesto.png',
      puntos: [
        _TutorialPunto(
          icono: Icons.person_outline,
          titulo: 'Datos del presupuesto',
          texto: 'Cliente, obra, lugar y persona a quien va dirigido.',
        ),
        _TutorialPunto(
          icono: Icons.description_outlined,
          titulo: 'Concepto',
          texto: 'Describe el trabajo, producto o servicio que vas a cotizar.',
        ),
        _TutorialPunto(
          icono: Icons.calculate_outlined,
          titulo: 'Cantidad, unidad y precio',
          texto:
              'PresupuestoIA calcula automáticamente el importe de cada concepto.',
        ),
        _TutorialPunto(
          icono: Icons.add,
          titulo: 'Agregar concepto',
          texto: 'Añádelo a la lista y continúa con los siguientes.',
        ),
      ],
    ),
    const _TutorialPagina(
      titulo: 'Revisa, edita y exporta',
      descripcion:
          'Antes de generar tus documentos puedes revisar conceptos e importes.',
      asset: 'assets/tutorial/05_conceptos_exportar.png',
      puntos: [
        _TutorialPunto(
          icono: Icons.edit_outlined,
          titulo: 'Editar',
          texto: 'Corrige un concepto antes de generar el documento.',
        ),
        _TutorialPunto(
          icono: Icons.delete_outline,
          titulo: 'Eliminar',
          texto:
              'Quita conceptos que ya no deban formar parte del presupuesto.',
        ),
        _TutorialPunto(
          icono: Icons.receipt_long_outlined,
          titulo: 'Subtotal, IVA y total',
          texto: 'Los importes se actualizan automáticamente.',
        ),
        _TutorialPunto(
          icono: Icons.picture_as_pdf_outlined,
          titulo: 'Vista previa PDF',
          texto: 'Revisa el documento antes de compartirlo o imprimirlo.',
        ),
        _TutorialPunto(
          icono: Icons.table_chart_outlined,
          titulo: 'Exportar Excel',
          texto: 'Genera una copia del presupuesto en formato Excel.',
        ),
      ],
    ),
    const _TutorialPagina(
      titulo: 'Administra tu historial',
      descripcion:
          'Los presupuestos guardados quedan disponibles para consultarlos posteriormente.',
      asset: 'assets/tutorial/06_historial.png',
      puntos: [
        _TutorialPunto(
          icono: Icons.search,
          titulo: 'Buscar',
          texto: 'Localiza presupuestos por cliente, obra o folio.',
        ),
        _TutorialPunto(
          icono: Icons.touch_app_outlined,
          titulo: 'Abrir y editar',
          texto:
              'Toca una tarjeta para abrir un presupuesto. Una edición desde Historial genera una revisión del folio, por ejemplo PRE-0002.1.',
        ),
        _TutorialPunto(
          icono: Icons.more_vert,
          titulo: 'Menú de opciones',
          texto:
              'Usa los tres puntos para duplicar un presupuesto o eliminarlo.',
        ),
      ],
    ),
  ];

  bool get _esUltimaPagina => _paginaActual == _paginas.length - 1;

  Future<void> _marcarTutorialComoVisto() async {
    final preferencias = SharedPreferencesAsync();
    await preferencias.setBool(_tutorialVistoKey, true);
  }

  Future<void> _finalizar() async {
    if (widget.mostrarComoAyuda) {
      if (mounted) Navigator.pop(context);
      return;
    }

    await _marcarTutorialComoVisto();

    if (!mounted) return;

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  Future<void> _saltar() async {
    if (widget.mostrarComoAyuda) {
      Navigator.pop(context);
      return;
    }

    await _marcarTutorialComoVisto();

    if (!mounted) return;

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  void _siguiente() {
    if (_esUltimaPagina) {
      _finalizar();
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  void _anterior() {
    if (_paginaActual == 0) return;

    _pageController.previousPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.mostrarComoAyuda,
        title: Text(
          widget.mostrarComoAyuda ? 'Tutorial' : 'Cómo usar PresupuestoIA',
        ),
        actions: [
          TextButton(
            onPressed: _saltar,
            child: Text(widget.mostrarComoAyuda ? 'Cerrar' : 'Omitir'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _paginas.length,
                onPageChanged: (indice) {
                  setState(() {
                    _paginaActual = indice;
                  });
                },
                itemBuilder: (context, index) {
                  return _TutorialPaginaWidget(pagina: _paginas[index]);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _paginas.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: index == _paginaActual ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: index == _paginaActual
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      if (_paginaActual > 0) ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _anterior,
                            icon: const Icon(Icons.arrow_back),
                            label: const Text('Anterior'),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        flex: _paginaActual > 0 ? 1 : 2,
                        child: FilledButton.icon(
                          onPressed: _siguiente,
                          icon: Icon(
                            _esUltimaPagina
                                ? Icons.check_circle_outline
                                : Icons.arrow_forward,
                          ),
                          label: Text(
                            _esUltimaPagina
                                ? (widget.mostrarComoAyuda
                                      ? 'Cerrar tutorial'
                                      : 'Comenzar')
                                : 'Siguiente',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TutorialPaginaWidget extends StatelessWidget {
  final _TutorialPagina pagina;

  const _TutorialPaginaWidget({required this.pagina});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            pagina.titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            pagina.descripcion,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1.35,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 360),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(pagina.asset, fit: BoxFit.fitWidth),
            ),
          ),
          const SizedBox(height: 22),
          ...pagina.puntos.map(
            (punto) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      punto.icono,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            punto.titulo,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            punto.texto,
                            style: const TextStyle(height: 1.3),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.swipe_vertical_outlined,
                size: 18,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                'Desliza para ver toda la explicación',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TutorialPagina {
  final String titulo;
  final String descripcion;
  final String asset;
  final List<_TutorialPunto> puntos;

  const _TutorialPagina({
    required this.titulo,
    required this.descripcion,
    required this.asset,
    required this.puntos,
  });
}

class _TutorialPunto {
  final IconData icono;
  final String titulo;
  final String texto;

  const _TutorialPunto({
    required this.icono,
    required this.titulo,
    required this.texto,
  });
}

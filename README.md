# PresupuestoIA

Aplicación móvil desarrollada con Flutter y Dart para crear, administrar y exportar presupuestos profesionales desde dispositivos Android.

PresupuestoIA permite personalizar los datos del negocio, logotipo, porcentaje de IVA y prefijo de folios, además de generar documentos PDF y Excel y mantener un historial local de presupuestos.

## Problema

La elaboración y administración de presupuestos requería un proceso manual que podía optimizarse.

PresupuestoIA nace como una solución para centralizar la captura de información, mantener un historial de presupuestos y generar documentos profesionales en PDF y Excel.

## Funcionalidades

- Configuración personalizada del negocio
- Selección de logotipo desde el dispositivo
- Prefijo configurable de 3 letras para folios
- Creación y edición de presupuestos
- Control de revisiones
- Historial y búsqueda
- Duplicación de presupuestos
- Generación de PDF
- Exportación a Excel
- Tutorial inicial de uso
- Persistencia local con SQLite

## Tecnologías

- Flutter
- Dart
- SQLite
- PDF
- Excel

## Estado del proyecto

Versión Beta.

La aplicación ya cuenta con una APK funcional y se encuentra en pruebas en dispositivo físico.

## Próximas mejoras

- Dictado por voz para captura de conceptos
- Mejoras de experiencia de usuario
- Pruebas en distintos dispositivos Android
- Preparación para publicación en Google Play

## Capturas

### Inicio

<img src="docs/screenshots/01_inicio_generico.png" width="300">

### Configuración del negocio

El usuario puede registrar los datos de su negocio, seleccionar un logotipo desde el dispositivo y definir el porcentaje de IVA que se utilizara en sus presupuestos

<img src="docs/screenshots/02_configuracion_datos.png" width="300">
<img src="docs/screenshots/03_configuracion_presupuesto.png" width="300">

*La configuracion se almacena localmente y se utiliza para personalizar los documentos generados.*

### Creación de presupuestos

<img src="docs/screenshots/04_nuevo_presupuesto.png" width="300">

### Conceptos y exportación

<img src="docs/screenshots/05_conceptos_exportar.png" width="300">

### Historial

Los presupuestos creados quedan almacenados localmente y pueden consultarse posteriormente. Desde el historial es posible uscar, abrir, duplicar o eliminar registros.

<img src="docs/screenshots/06_historial.png" width="300">

*Las modificaciones realizadas desde el historial generan revisiones del folio original.*

## Autor

Gabriel Zamora

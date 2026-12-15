# Contexto técnico de dotfiles

## Identidad y alcance

- Repositorio: ninpl/dotfiles.
- Rama principal: main.
- Idioma de mantenimiento: español.
- Plataforma activa: Windows 10/11.
- Objetivo: preparar PowerShell 7 y gestionar de forma segura YASB v2.
- El instalador se está reconstruyendo incrementalmente. En esta fase no administra otros programas ni configuraciones.
- Los archivos de configuraciones anteriores siguen conservados en el árbol, pero no participan en el asistente, el instalador ni el actualizador activos.

Este documento describe únicamente el comportamiento implementado. No convierte futuras integraciones en funciones disponibles.

## Estructura activa

- AGENTS.md: instrucciones comunes para agentes.
- CLAUDE.md: punto de entrada para Claude.
- .agents/CONTEXTO_TECNICO.md: este documento.
- .agents/skills/: skills de referencia.
- .claude/skills/: copias sincronizadas de las skills.
- .github/workflows/validar.yml: validación estática en Windows.
- iniciar.ps1: bootstrap obligatorio de PowerShell 7 y lanzador del asistente.
- arranque/instalar.ps1: asistente Total/Parcial para YASB v2.
- arranque/actualizar.ps1: actualización interactiva de YASB v2 ya instalado.
- arranque/modulos/yasb.ps1: diagnóstico, detección, instalación, actualización y backup de YASB.
- paquetes/yasb.json: manifiesto activo de YASB.
- windows/yasb/v2/: ubicación fuente versionada reservada para la configuración base y los paquetes de temas de YASB v2; todavía no está conectada al directorio activo.
- pruebas/validar.ps1: análisis sintáctico, validación de manifiestos, referencias y skills.
- res/: recursos visuales del README.

Las carpetas y manifiestos de configuraciones anteriores pueden seguir presentes por compatibilidad y conservación de datos. No son consumidos por el sistema activo y no deben añadirse al flujo por iniciativa propia.

## Bootstrap de PowerShell

iniciar.ps1 está diseñado para ejecutarse desde Windows PowerShell 5.1. Comprueba Windows y WinGet, detecta PowerShell 7, instala la versión estable si falta y consulta las actualizaciones disponibles cuando ya está instalado. El código WinGet -1978335212 se interpreta como ausencia de actualizaciones aplicables.

Cuando PowerShell 7 está disponible, iniciar.ps1 utiliza la ruta del ejecutable detectado para lanzar arranque/instalar.ps1. La preparación de PowerShell no es opcional.

## Flujo Total y Parcial

arranque/instalar.ps1 acepta opcionalmente -Modo Total o -Modo Parcial. Sin parámetro pregunta qué modo utilizar.

1. Total: diagnostica YASB y ejecuta la acción necesaria (instalar si falta o actualizar si hay una release estable v2 posterior). No pregunta otra vez.
2. Parcial: ejecuta el mismo diagnóstico y pregunta únicamente cuando hay una instalación o actualización pendiente.
3. Si YASB ya está actualizado, no formula preguntas adicionales.
4. Si la detección resulta ambigua, el programa no se reconoce o la versión principal no es v2, no modifica el sistema.

La versión principal v2 es la única gestionada. No hay selector v2/v3 porque v3 todavía no está integrado.

## YASB v2

### Manifiesto

paquetes/yasb.json declara:

- Identificador WinGet: AmN.yasb.
- Repositorio oficial: amnweb/yasb.
- Versión principal administrada: 2.
- Nombre de instalación MSI: YASB Reborn.
- UpgradeCode MSI: {3F620CF5-07B5-47FD-8E37-9CA8AD14B608}.
- Variable de ruta personalizada: YASB_CONFIG_HOME.
- Ruta predeterminada de configuración: $HOME/.config/yasb.
- Archivos principales de configuración: config.yaml y styles.css.

### Diagnóstico

arranque/modulos/yasb.ps1 consulta la API de releases de GitHub, excluye borradores y prereleases y selecciona la mayor versión estable 2.x. El paquete se instala desde WinGet con la versión exacta devuelta por la release.

La detección MSI busca el nombre real de Aplicaciones instaladas: YASB Reborn. También comprueba si hay un ejecutable o proceso YASB sin una entrada MSI reconocida. Si encuentra varias entradas, una versión ilegible o una instalación no registrada, se detiene para evitar duplicados.

Reglas:
- No instalado: acción pendiente de instalación.
- Versión v2 inferior a la última estable v2: actualización pendiente.
- Misma versión: correcto, sin operación.
- Versión superior a la release consultada: no degradar.
- Otra versión principal: no modificar.
- Varias entradas o instalación no registrada: no modificar.
- WinGet o consulta de release no disponible: no ejecutar acciones sin verificar la versión objetivo.

### Configuración versionada del repositorio

`windows/yasb/v2/` es la ubicación canónica para almacenar nuestra configuración fuente:

- `windows/yasb/v2/config.yaml`: configuración base de barras, widgets y comportamiento.
- `windows/yasb/v2/styles.css`: estilos base.
- `windows/yasb/v2/temas/<slug>/`: paquetes de temas autocontenidos con `config.yaml`, `styles.css`, `README.md` y una carpeta `assets/` opcional.

Cada tema incluye ambos archivos para conservar conjuntamente su distribución de widgets y su aspecto visual. La estructura sigue el formato de paquetes de temas de YASB v2. Por ahora solo están versionados los README que documentan la estructura; no se ha creado una configuración personal ni se ha importado ningún tema.

Esta ubicación es fuente de Git, no el directorio que carga la aplicación. No se debe cambiar `YASB_CONFIG_HOME` para apuntar al repositorio ni sincronizar los archivos todavía.

Los archivos `.env` no se versionan. Las variables privadas permanecen en el directorio activo local de YASB.

### Configuración del usuario

El módulo lee YASB_CONFIG_HOME en ámbitos de proceso, usuario o máquina. Si no está definida, usa $HOME/.config/yasb.

La configuración activa se clasifica según existan config.yaml y styles.css: existente, incompleta, carpeta vacía o sin configurar. Esta clasificación es informativa; la carpeta fuente windows/yasb/v2 todavía no contiene esos archivos y el instalador no copia ni modifica la configuración activa.

La primera ejecución de YASB dispone de su propio asistente, que crea config.yaml y styles.css. No se debe iniciar ni modificar la configuración en nombre del usuario sin añadir primero una configuración propia aprobada.

Antes de actualizar una instalación, el módulo respalda el contenido actual en:
$HOME/.config/dotfiles/copias/yasb/<fecha>/

La instalación inicial no modifica la carpeta de configuración.

### Ciclo de vida de YASB durante una actualización

Si YASB está abierto, arranque/modulos/yasb.ps1 resuelve la CLI oficial `yasbc.exe` mediante PATH, registro MSI, ruta del proceso o rutas de instalación habituales. Ejecuta `stop --silent`, espera a que termine y solo recurre a `stop --force --silent` si el cierre normal no funciona. No utiliza Stop-Process ni taskkill.

Si no encuentra la CLI o el proceso no termina, cancela la actualización antes de ejecutar WinGet. El backup de configuración se realiza después del cierre. Al terminar —también si la actualización falla— intenta restaurar el estado previo: reinicia YASB solo si estaba abierto al comenzar. Si estaba cerrado, lo deja cerrado. La instalación inicial no inicia la aplicación automáticamente.

### Actualizador

arranque/actualizar.ps1 administra únicamente YASB v2. Si no está instalado, informa y no instala. Si no hay actualización, no pregunta. Si hay una release v2 posterior, solicita confirmación antes de aplicar la actualización.

## Componentes heredados

Los manifiestos y carpetas que pertenecen a la configuración anterior no se usan desde arranque/instalar.ps1 ni arranque/actualizar.ps1. Se conservan sin cambios para no borrar datos del usuario durante esta reconstrucción. No deben volver a activarse hasta que se solicite su integración individual.

## Validación

pruebas/validar.ps1 comprueba:

- Existencia de los archivos de entrada y módulo YASB.
- Sintaxis de todos los archivos PowerShell del repositorio.
- Validez sintáctica de los archivos JSON.
- Coherencia del paquete WinGet, versión mayor, nombre MSI y UpgradeCode de YASB.
- Diagnóstico Total/Parcial y confirmación contextual.
- Ausencia de referencias a componentes aplazados en los scripts activos.
- Ausencia de rutas personales detectables en configuraciones compartidas.
- Enlaces locales del README.
- Existencia y sincronización de skills entre .agents/ y .claude/.

GitHub Actions ejecuta estas comprobaciones en windows-latest. La CI no instala YASB ni modifica perfiles del runner. Una validación verde no demuestra una instalación real en el equipo personal.

## Limitaciones actuales

- Solo YASB v2 está integrado.
- La ubicación fuente windows/yasb/v2 ya está creada y documentada, pero todavía no contiene config.yaml, styles.css ni temas personales.
- No existe aún sincronización entre la fuente versionada y el directorio activo de YASB.
- La detección MSI depende de la información registrada por Windows; las instalaciones portables o externas que no estén registradas se bloquean si se detecta un proceso o comando conocido, pero la búsqueda no puede garantizar la detección de todos los directorios portables inactivos.
- No hay pruebas de instalación real en una máquina limpia.
- No hay integración Linux.

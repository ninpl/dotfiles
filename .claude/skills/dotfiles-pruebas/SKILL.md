---
name: dotfiles-pruebas
description: Validar el bootstrap, el diagnóstico de YASB, los manifiestos y la coherencia del instalador sin modificar el equipo.
---

# Pruebas de dotfiles

## Validación automatizada

pruebas/validar.ps1 comprueba:
- Archivos obligatorios del flujo activo.
- Sintaxis de todos los archivos PowerShell del repositorio.
- Validez de los JSON.
- Identificador WinGet, versión mayor, repositorio, nombre MSI y UpgradeCode de YASB.
- Bootstrap obligatorio de PowerShell 7.
- Diagnóstico y selección Total/Parcial.
- Pregunta contextual del modo Parcial.
- Exclusión de componentes aplazados en los scripts activos.
- Detección de rutas personales en configuraciones compartidas.
- Enlaces locales del README.
- Metadatos y sincronización SHA-256 de las skills .agents y .claude.

## Comando

Desde la raíz, en PowerShell 7:

    pwsh -NoProfile -File ./pruebas/validar.ps1

GitHub Actions ejecuta este script en windows-latest. La CI no instala YASB, no ejecuta WinGet y no modifica configuraciones del runner.

## Método de iteración

1. Ejecuta la validación antes de modificar para conocer el estado inicial.
2. Cambia un bloque pequeño.
3. Ejecuta análisis sintáctico y pruebas pertinentes.
4. Revisa los logs completos si falla.
5. Repite la validación completa después de corregir.
6. Comprueba las referencias y la sincronización de skills.
7. Distingue CI, análisis estático y ejecución real.

## Límites

- Parsear un script no demuestra que sus comandos funcionen en un Windows personal.
- Validar el manifiesto no demuestra que WinGet o GitHub estén disponibles en el equipo.
- No hay una prueba de instalación integral en una máquina limpia.
- No instales ni actualices software durante las pruebas.
- No sobrescribas archivos reales del usuario; usa directorios temporales para pruebas de backup.

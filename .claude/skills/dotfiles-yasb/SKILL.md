---
name: dotfiles-yasb
description: Diagnosticar, instalar y actualizar YASB v2 sin sobrescribir la configuración personal.
---

# YASB v2

## Alcance

Esta skill cubre exclusivamente la integración activa de YASB v2 en ninpl/dotfiles. No integra YASB 3 ni otros programas.

Archivos:
- paquetes/yasb.json
- arranque/modulos/yasb.ps1
- arranque/instalar.ps1
- arranque/actualizar.ps1

## Diagnóstico

- Consulta releases oficiales de amnweb/yasb.
- Excluye borradores y prereleases y elige la última versión estable 2.x.
- Detecta el MSI por el nombre de registro YASB Reborn.
- Comprueba comandos y procesos conocidos si no hay entrada MSI.
- Resuelve la configuración desde YASB_CONFIG_HOME o $HOME/.config/yasb.
- Informa si config.yaml y styles.css existen, sin modificarlos.

## Comportamiento

- Si YASB no está instalado, Total instala; Parcial pregunta una sola vez.
- Si hay una versión v2 más reciente, Total actualiza; Parcial pregunta una sola vez.
- Si ya está actualizado, no preguntes nada.
- Si la instalación es ambigua, no está registrada o no se puede interpretar, detente.
- No cambies entre versiones principales ni hagas downgrade.
- Comprueba que WinGet ofrece la versión exacta antes de operar.


## Ciclo de vida del proceso

Antes de actualizar, comprueba si el proceso YASB está activo.

- Si está activo, localiza la CLI oficial `yasbc.exe` mediante el PATH, la ubicación MSI, la carpeta del ejecutable activo o las rutas de instalación habituales.
- Ejecuta primero `yasbc.exe stop --silent` y espera a que desaparezca el proceso.
- Si no se cierra, intenta `yasbc.exe stop --force --silent` y vuelve a comprobarlo.
- No uses `Stop-Process`, `taskkill` ni cierres directos del proceso.
- Si no se encuentra la CLI o YASB sigue activo, cancela la actualización sin ejecutar WinGet.
- Realiza el backup después de detener YASB para copiar una configuración estable.
- Tras la operación, vuelve a iniciar YASB únicamente si estaba activo antes. Intenta restaurar ese estado también si la actualización falla.
- Si estaba cerrado antes de actualizar, debe permanecer cerrado. Una instalación nueva no inicia YASB automáticamente desde el instalador.

## Configuración y backups

- No generes configuración por defecto desde dotfiles.
- No reemplaces config.yaml, styles.css, temas ni widgets del usuario.
- Antes de actualizar, copia el contenido de la carpeta de configuración a $HOME/.config/dotfiles/copias/yasb/<fecha>/.
- La instalación inicial no modifica la carpeta de configuración.
- El asistente inicial de YASB crea la configuración al iniciar la aplicación por primera vez.

## Validación

Prueba la clasificación de instalación ausente, actualizada, actualizable, versión incompatible y detección ambigua. Comprueba que el modo Parcial solo pregunta cuando hay una operación real. No ejecutes WinGet ni modifiques el equipo durante CI.

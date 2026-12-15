---
name: dotfiles-instalacion
description: Mantener el bootstrap obligatorio y la instalación o actualización contextual de YASB v2.
---

# Instalación y actualización

## Flujo activo

- iniciar.ps1 se ejecuta desde Windows PowerShell 5.1. Preparar PowerShell 7 es obligatorio y no debe convertirse en una pregunta opcional.
- arranque/instalar.ps1 admite Total y Parcial.
- arranque/modulos/yasb.ps1 diagnostica y administra únicamente YASB v2.
- arranque/actualizar.ps1 actualiza únicamente YASB v2 que ya esté instalado.

## Modos

- Total diagnostica YASB y ejecuta la acción necesaria sin pedir confirmación adicional.
- Parcial ejecuta el mismo diagnóstico y pregunta solo si YASB debe instalarse o actualizarse.
- Si YASB está actualizado, no debe formular preguntas adicionales.
- Si la detección es ambigua, el registro no permite identificar la versión o se detecta una instalación sin registro MSI, no instales otra copia.
- No hay selector v2/v3: la única integración actual es YASB v2.

## Detección e instalación

- Detecta el nombre MSI oficial YASB Reborn en el Registro de Windows.
- Comprueba comandos y procesos conocidos cuando no hay una entrada MSI.
- Consulta las releases de GitHub y filtra versiones estables 2.x; excluye borradores y prereleases.
- Comprueba que WinGet ofrece la versión exacta antes de ejecutar la instalación o actualización.
- No realices downgrades ni cambios entre versiones principales.
- La instalación no debe sobrescribir la configuración actual del usuario.

## Copias de seguridad

- Resuelve YASB_CONFIG_HOME si existe; de lo contrario utiliza $HOME/.config/yasb.
- Antes de actualizar, copia el contenido de la configuración a $HOME/.config/dotfiles/copias/yasb/<fecha>/.
- No borres backups previos.
- No copies archivos de configuración desde el repositorio mientras no exista una configuración YASB versionada y aprobada.

## Límites

- No instales ni actualices componentes ajenos a YASB.
- No uses winget upgrade --all.
- No ejecutes instalaciones en CI ni durante las pruebas.
- No ejecutes el instalador en el equipo personal sin autorización expresa.
- Distingue diagnóstico, simulación, validación estática y ejecución real.

## Pruebas

Comprueba sintaxis, rutas, casos de YASB ausente, actualizado, actualizable, versión incompatible y detección ambigua. No hagas pruebas destructivas contra la configuración real del usuario.

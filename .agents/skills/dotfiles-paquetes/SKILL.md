---
name: dotfiles-paquetes
description: Mantener el manifiesto activo y la gestión versionada de YASB v2.
---

# Manifiestos de paquetes

## Alcance actual

El único manifiesto consumido por el instalador y el actualizador activos es paquetes/yasb.json. Los manifiestos de programas, módulos y fuentes anteriores se conservan como archivos heredados y no se leen desde el flujo activo.

## YASB

- Identificador WinGet: AmN.yasb.
- Repositorio oficial: amnweb/yasb.
- Versión principal administrada: 2.
- Nombre de registro MSI: YASB Reborn.
- UpgradeCode MSI conocido: {3F620CF5-07B5-47FD-8E37-9CA8AD14B608}.
- Variable de ruta de configuración: YASB_CONFIG_HOME.
- Ruta predeterminada: $HOME/.config/yasb.
- Archivos de configuración creados por el asistente de YASB: config.yaml y styles.css.

## Reglas de versión

- Consulta las releases oficiales de GitHub.
- Excluye borradores y prereleases.
- Selecciona la mayor versión estable que pertenezca a 2.x.
- Comprueba que WinGet ofrece la versión exacta antes de instalar o actualizar.
- No uses el alias de última versión de WinGet sin fijar la versión descubierta; así se evita pasar accidentalmente a otra versión principal.
- No realices downgrades.
- Si la versión instalada no se puede interpretar, detente.

## Detección

- Prioriza la entrada MSI con nombre YASB Reborn.
- Si no hay entrada MSI pero se detecta un comando o proceso YASB, no intentes instalar una segunda copia.
- Si aparecen varias entradas distintas, detente y solicita revisión manual.
- No declares que una instalación portable está detectada si solo has comprobado el Registro.

## Configuración

- Respeta YASB_CONFIG_HOME si está definido.
- No inventes config.yaml ni styles.css.
- No reemplaces configuraciones personales.
- Antes de actualizar, guarda una copia fechada fuera del repositorio.
- No instales ni descargues fuentes o temas en esta fase.

## Validación

- Valida paquetes/yasb.json con ConvertFrom-Json.
- Comprueba el identificador, la versión mayor, el repositorio y los datos MSI.
- Comprueba que el módulo y el instalador consumen ese manifiesto.
- No uses el manifiesto como inventario global del equipo.

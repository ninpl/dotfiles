---
name: dotfiles-komorebi
description: Mantener Komorebi y WHKD coordinados, respetando la configuración generada, el inicio manual y los destinos de usuario.
---

# Komorebi y WHKD

## Archivos y destinos
- `windows/komorebi/komorebi.ps1`: configuración principal.
- `windows/komorebi/komorebi.generado.ps1`: reglas generadas por `komorebic.exe`.
- `windows/whkd/whkdrc`: atajos y comandos.
- Destino Komorebi: `$HOME/.config/komorebi/`.
- Destino WHKD: `$HOME/.config/whkdrc`.
- Variable de entorno: `KOMOREBI_CONFIG_HOME`.
- Inicio manual: `arranque/iniciar-komorebi.ps1`.

## Coherencia entre archivos
- El script principal debe cargar exactamente `komorebi.generado.ps1` con el nombre versionado actual `komorebi.generado.ps1`.
- El instalador debe copiar ambos scripts al mismo directorio.
- El inicio debe establecer `KOMOREBI_CONFIG_HOME` antes de ejecutar `komorebic`.
- El perfil de PowerShell no debe iniciar Komorebi automáticamente.
- No dupliques instancias: comprueba el proceso antes de iniciar.
- WHKD utiliza `whkd.exe` y el comando `whkd`; no sustituyas esos nombres por `swhkd`.

## Reglas sobre configuración generada
El archivo `komorebi.generado.ps1` contiene reglas creadas por la herramienta. Conserva su cabecera de generación y evita reescribirlo manualmente como si fuera el archivo principal. Antes de regenerarlo, confirma el comando y la versión de Komorebi disponible y conserva una copia del resultado anterior.

## Atajos WHKD
- Respeta la sintaxis de WHKD y el intérprete declarado por `.shell`.
- Verifica los comandos `taskkill`, `Start-Process` y las herramientas invocadas por cada atajo.
- No cambies combinaciones de teclas sin revisar conflictos y comentarios asociados.
- Los comandos particulares del equipo no deben incluir rutas personales en el archivo compartido.

## Validación
- Comprueba que Komorebi principal referencia el archivo generado correcto.
- Comprueba que el instalador copia las mismas rutas y nombres.
- Comprueba que no hay referencias a `swhkd`.
- Analiza los scripts PowerShell sintácticamente.
- La CI no debe ejecutar `komorebic start`, `whkd` ni instalar Komorebi.

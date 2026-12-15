---
name: dotfiles-paquetes
description: Gestionar manifiestos WinGet, módulos PowerShell y fuentes con identificadores verificables y alcance controlado.
---

# Manifiestos de paquetes

## Manifiestos actuales
- `paquetes/aplicaciones.json`: aplicaciones instalables con WinGet.
- `paquetes/modulos-powershell.json`: módulos instalables desde PSGallery.
- `paquetes/fuentes.json`: fuentes y procedimientos de instalación manual.
- `paquetes/yasb.json`: paquete WinGet `AmN.yasb`, repositorio `amnweb/yasb` y rama mayor 2.

## YASB
- Mantén YASB en un manifiesto propio porque requiere seleccionar y conservar la versión principal.
- El módulo de YASB debe consultar releases estables 2.x y excluir prereleases y borradores.
- Comprueba que WinGet ofrece la versión exacta antes de instalar o actualizar.
- No permitas que la actualización cambie automáticamente a YASB 3.
- Detecta la versión existente y evita duplicados o downgrades; si el inventario es ambiguo, detente.
- Conserva y respalda la configuración local antes de actualizar; no inventes una configuración por defecto ni sobrescribas la del usuario.

## WinGet
- Usa identificadores exactos en lugar de búsquedas ambiguas por nombre.
- Antes de añadir o cambiar un identificador, comprueba el paquete con `winget show --id IDENTIFICADOR --exact` o una búsqueda equivalente.
- Registra nombre e identificador tal como los devuelve el catálogo; no inventes IDs.
- No fijes versiones arbitrarias si el manifiesto sigue el modelo actual de versión estable disponible.
- No añadas aplicaciones a menos que formen parte del entorno documentado y su instalación esté solicitada.
- La instalación debe usar `--id`, `--exact` y aceptar los acuerdos de origen/paquete de forma explícita.
- No uses `winget upgrade --all` ni modifiques aplicaciones ajenas al manifiesto.

## Módulos PowerShell
- Declara el nombre exacto del módulo y el repositorio en el manifiesto.
- Instala para `CurrentUser`; no requieras elevación global por defecto.
- Comprueba disponibilidad con `Get-Module -ListAvailable`.
- No reemplaces un módulo por otro de nombre parecido sin comprobar consumidores del perfil.

## Fuentes
- Declara familia tipográfica, licencia, origen e instrucciones.
- Mantén la instalación manual cuando el paquete no esté automatizado y validado.
- No descargues ni instales archivos de fuentes durante CI.
- No afirmes que una fuente está instalada solo porque aparece en el manifiesto.

## Validación de manifiestos
- Valida cada JSON con `ConvertFrom-Json`.
- Comprueba claves obligatorias, IDs vacíos y duplicados.
- Asegura que instalador y actualizador lean el manifiesto correcto.
- Si un cambio añade una dependencia, actualiza README y contexto técnico.
- No uses los manifiestos como inventario global del equipo.

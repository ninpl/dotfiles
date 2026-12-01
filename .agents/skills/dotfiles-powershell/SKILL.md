---
name: dotfiles-powershell
description: Modificar el perfil compartido de PowerShell, sus módulos, funciones y personalizaciones locales con compatibilidad y portabilidad.
---

# PowerShell en dotfiles

## Archivos relevantes
- `windows/powershell/Microsoft.PowerShell_profile.ps1`: perfil compartido instalado como `$PROFILE.CurrentUserCurrentHost`.
- `windows/powershell/perfil.local.ejemplo.ps1`: plantilla de personalización por equipo.
- `$HOME/.config/dotfiles/perfil.local.ps1`: archivo local real, excluido de Git.
- `paquetes/modulos-powershell.json`: módulos requeridos desde PSGallery.

## Reglas del perfil compartido
- Mantén funciones, alias y configuración común sin rutas de usuario, letras de unidad ni nombres de host particulares.
- Coloca rutas de desarrollo, conexiones SSH y utilidades específicas en `perfil.local.ps1`.
- Carga el archivo local solo cuando exista; un equipo limpio debe poder iniciar PowerShell sin él.
- Importa módulos de forma tolerante cuando no estén instalados, salvo que la operación actual los requiera expresamente.
- No inicies Komorebi desde el perfil: su ciclo de vida se controla con `arranque/iniciar-komorebi.ps1`.
- Evita ejecutar comandos con efectos secundarios al abrir una shell.

## Compatibilidad
- Mantén compatibilidad con Windows PowerShell 5.1 cuando sea razonable y comprueba también PowerShell 7.
- No uses sintaxis exclusiva de PowerShell 7 en el perfil común sin documentar por qué.
- Usa `Join-Path` para construir rutas; no concatenes rutas mediante `+` dentro de argumentos de comandos.
- Usa `Test-Path -LiteralPath` para rutas que pueden contener caracteres especiales.
- Usa `Get-Command` y `Get-Module -ListAvailable` antes de asumir que una herramienta o módulo está disponible.
- Respeta el ámbito `CurrentUser` al instalar módulos desde el manifiesto.

## Instalación y cambios
El instalador obtiene la ruta de destino desde `$PROFILE`, conserva una copia anterior cuando el archivo cambia y evita copiarlo cuando los hashes coinciden. No reemplaces ese mecanismo por una copia destructiva.

Al cambiar nombres de funciones, alias o rutas locales, revisa `perfil.local.ejemplo.ps1`, README y el contexto técnico. No incluyas valores reales del archivo local en documentación o ejemplos.

## Validación
- Analiza todos los `.ps1` con el parser de PowerShell.
- Comprueba que las rutas de archivos locales se calculan desde `$HOME`.
- Valida el perfil en un entorno donde no exista `perfil.local.ps1`.
- Distingue entre sintaxis correcta y ejecución real de comandos o módulos.

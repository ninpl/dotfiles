# Perfil compartido de PowerShell.
# La configuración particular de cada equipo va fuera del repositorio.

if (Get-Module -ListAvailable -Name Terminal-Icons) { Import-Module Terminal-Icons }
if (Get-Module -ListAvailable -Name posh-git) { Import-Module posh-git }

# Funciones comunes.
function Ir-Home { Set-Location $HOME }
function Ir-Perfil { if (Get-Command code -ErrorAction SilentlyContinue) { code $PROFILE } else { notepad $PROFILE } }
function Reiniciar-Perfil { . $PROFILE }
function Abrir-Directorio { Start-Process . }
function Volver-Directorio { Set-Location .. }

# Alias comunes.
Set-Alias -Name home -Value Ir-Home
Set-Alias -Name perfil -Value Ir-Perfil
Set-Alias -Name r -Value Reiniciar-Perfil
Set-Alias -Name abrir -Value Abrir-Directorio
Set-Alias -Name .. -Value Volver-Directorio

# Oh My Posh: el tema se instala en la carpeta de configuración del usuario.
$TemaOhMyPosh = Join-Path $HOME '.config\dotfiles\oh-my-posh\n9p.omp.json'
if ((Get-Command oh-my-posh -ErrorAction SilentlyContinue) -and (Test-Path -LiteralPath $TemaOhMyPosh)) {
    oh-my-posh init pwsh --config $TemaOhMyPosh | Invoke-Expression
}

# Extensiones y rutas específicas del equipo.
$PerfilLocal = Join-Path $HOME '.config\dotfiles\perfil.local.ps1'
if (Test-Path -LiteralPath $PerfilLocal) { . $PerfilLocal }

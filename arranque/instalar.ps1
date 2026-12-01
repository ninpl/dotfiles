[CmdletBinding()]
param(
    [ValidateSet('PowerShell', 'Terminal', 'Komorebi', 'OhMyPosh', 'Aplicaciones')]
    [string[]]$Componentes,
    [switch]$Todo
)

$ErrorActionPreference = 'Stop'
$Raiz = Split-Path -Parent $PSScriptRoot
$ComponentesDisponibles = @('PowerShell', 'Terminal', 'Komorebi', 'OhMyPosh', 'Aplicaciones')

function Escribir-Estado([string]$Mensaje) { Write-Host "[OK] $Mensaje" -ForegroundColor Green }
function Escribir-Aviso([string]$Mensaje) { Write-Host "[AVISO] $Mensaje" -ForegroundColor Yellow }

function Copiar-ConRespaldo([string]$Origen, [string]$Destino) {
    if (-not (Test-Path -LiteralPath $Origen -PathType Leaf)) { throw "No existe el archivo de origen: $Origen" }
    $Directorio = Split-Path -Parent $Destino
    if (-not (Test-Path -LiteralPath $Directorio)) { New-Item -ItemType Directory -Path $Directorio -Force | Out-Null }
    if (Test-Path -LiteralPath $Destino -PathType Leaf) {
        $HashOrigen = (Get-FileHash -LiteralPath $Origen -Algorithm SHA256).Hash
        $HashDestino = (Get-FileHash -LiteralPath $Destino -Algorithm SHA256).Hash
        if ($HashOrigen -eq $HashDestino) { Escribir-Estado "Sin cambios: $Destino"; return }
        $Respaldo = "$Destino.copia.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Copy-Item -LiteralPath $Destino -Destination $Respaldo
        Escribir-Estado "Copia de seguridad: $Respaldo"
    }
    Copy-Item -LiteralPath $Origen -Destination $Destino -Force
    Escribir-Estado "Instalado: $Destino"
}

function Instalar-Aplicaciones {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { throw 'WinGet no está disponible. Instala App Installer desde Microsoft Store.' }
    $Manifiesto = Get-Content -LiteralPath (Join-Path $Raiz 'paquetes\aplicaciones.json') -Raw | ConvertFrom-Json
    foreach ($Aplicacion in $Manifiesto.aplicaciones) {
        Write-Host "`n[INFO] $($Aplicacion.nombre) ($($Aplicacion.id))"
        & winget list --id $Aplicacion.id --exact --source winget --accept-source-agreements *> $null
        if ($LASTEXITCODE -eq 0) { Escribir-Estado 'Ya está instalada'; continue }
        & winget install --id $Aplicacion.id --exact --source winget --accept-package-agreements --accept-source-agreements
        if ($LASTEXITCODE -ne 0) { throw "WinGet no pudo instalar $($Aplicacion.id). Código: $LASTEXITCODE" }
        Escribir-Estado "Aplicación instalada: $($Aplicacion.nombre)"
    }
}

function Instalar-ModulosPowerShell {
    if (-not (Get-Command Install-Module -ErrorAction SilentlyContinue)) { throw 'Install-Module no está disponible. Comprueba PowerShellGet.' }
    $Manifiesto = Get-Content -LiteralPath (Join-Path $Raiz 'paquetes\modulos-powershell.json') -Raw | ConvertFrom-Json
    foreach ($Modulo in $Manifiesto.modulos) {
        if (Get-Module -ListAvailable -Name $Modulo.nombre) { Escribir-Estado "Módulo disponible: $($Modulo.nombre)"; continue }
        Install-Module -Name $Modulo.nombre -Repository $Manifiesto.repositorio -Scope CurrentUser -Force -AllowClobber
        if (-not (Get-Module -ListAvailable -Name $Modulo.nombre)) { throw "No se pudo instalar el módulo $($Modulo.nombre)." }
        Escribir-Estado "Módulo instalado: $($Modulo.nombre)"
    }
}

function Instalar-PowerShell {
    $Destino = $PROFILE.CurrentUserCurrentHost
    if ([string]::IsNullOrWhiteSpace($Destino)) { throw 'No se pudo determinar la ruta del perfil actual de PowerShell.' }
    Copiar-ConRespaldo (Join-Path $Raiz 'windows\powershell\Microsoft.PowerShell_profile.ps1') $Destino
    Instalar-ModulosPowerShell
    $DirectorioLocal = Join-Path $HOME '.config\dotfiles'
    $Ejemplo = Join-Path $DirectorioLocal 'perfil.local.ejemplo.ps1'
    if (-not (Test-Path -LiteralPath $Ejemplo)) {
        if (-not (Test-Path -LiteralPath $DirectorioLocal)) { New-Item -ItemType Directory -Path $DirectorioLocal -Force | Out-Null }
        Copy-Item -LiteralPath (Join-Path $Raiz 'windows\powershell\perfil.local.ejemplo.ps1') -Destination $Ejemplo
        Escribir-Estado "Plantilla local creada: $Ejemplo"
    }
}

function Instalar-OhMyPosh {
    $Destino = Join-Path $HOME '.config\dotfiles\oh-my-posh\n9p.omp.json'
    Copiar-ConRespaldo (Join-Path $Raiz 'windows\oh-my-posh\n9p.omp.json') $Destino
}

function Instalar-Terminal {
    $DirectorioEmpaquetado = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState'
    $DirectorioDesempaquetado = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal'
    $Candidatos = @((Join-Path $DirectorioEmpaquetado 'settings.json'), (Join-Path $DirectorioDesempaquetado 'settings.json'))
    $Destino = $Candidatos | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
    if (-not $Destino) {
        $Paquete = $null
        if (Get-Command Get-AppxPackage -ErrorAction SilentlyContinue) { $Paquete = Get-AppxPackage -Name Microsoft.WindowsTerminal -ErrorAction SilentlyContinue }
        if ($Paquete) { $Destino = Join-Path $DirectorioEmpaquetado 'settings.json' }
        else { $Destino = Join-Path $DirectorioDesempaquetado 'settings.json' }
    }
    Copiar-ConRespaldo (Join-Path $Raiz 'windows\terminal\settings.json') $Destino
}

function Instalar-Komorebi {
    $Directorio = Join-Path $HOME '.config\komorebi'
    Copiar-ConRespaldo (Join-Path $Raiz 'windows\komorebi\komorebi.ps1') (Join-Path $Directorio 'komorebi.ps1')
    Copiar-ConRespaldo (Join-Path $Raiz 'windows\komorebi\komorebi.generado.ps1') (Join-Path $Directorio 'komorebi.generado.ps1')
    Copiar-ConRespaldo (Join-Path $Raiz 'windows\whkd\whkdrc') (Join-Path $HOME '.config\whkdrc')
    [Environment]::SetEnvironmentVariable('KOMOREBI_CONFIG_HOME', $Directorio, 'User')
    $env:KOMOREBI_CONFIG_HOME = $Directorio
    Escribir-Estado "KOMOREBI_CONFIG_HOME configurado: $Directorio"
}

if ($env:OS -ne 'Windows_NT') { throw 'Este instalador está preparado para Windows.' }

if ($Todo) { $Seleccionados = $ComponentesDisponibles }
elseif ($PSBoundParameters.ContainsKey('Componentes')) { $Seleccionados = @($Componentes | Select-Object -Unique) }
else {
    Write-Host 'Componentes disponibles:'
    Write-Host '  1. Todo'
    Write-Host '  2. PowerShell'
    Write-Host '  3. Terminal'
    Write-Host '  4. Komorebi y WHKD'
    Write-Host '  5. Oh My Posh'
    Write-Host '  6. Aplicaciones (WinGet)'
    $Respuesta = Read-Host 'Selecciona uno o varios números separados por comas'
    $Seleccionados = @()
    foreach ($Numero in ($Respuesta -split ',' | ForEach-Object { $_.Trim() })) {
        switch ($Numero) {
            '1' { $Seleccionados = $ComponentesDisponibles; break }
            '2' { $Seleccionados += 'PowerShell' }
            '3' { $Seleccionados += 'Terminal' }
            '4' { $Seleccionados += 'Komorebi' }
            '5' { $Seleccionados += 'OhMyPosh' }
            '6' { $Seleccionados += 'Aplicaciones' }
            '0' { return }
            default { if ($Numero) { Escribir-Aviso "Opción ignorada: $Numero" } }
        }
    }
    $Seleccionados = @($Seleccionados | Select-Object -Unique)
}

if (-not $Seleccionados -or $Seleccionados.Count -eq 0) { Write-Host 'No se seleccionaron componentes.'; return }
Write-Host "Componentes seleccionados: $($Seleccionados -join ', ')"
if ($Seleccionados -contains 'Aplicaciones') { Instalar-Aplicaciones }
if ($Seleccionados -contains 'PowerShell') { Instalar-PowerShell }
if ($Seleccionados -contains 'Terminal') { Instalar-Terminal }
if ($Seleccionados -contains 'Komorebi') { Instalar-Komorebi }
if ($Seleccionados -contains 'OhMyPosh') { Instalar-OhMyPosh }

Write-Host "`nInstalación finalizada. Abre una nueva terminal para cargar las variables de entorno." -ForegroundColor Cyan

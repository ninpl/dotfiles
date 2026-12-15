[CmdletBinding()]
param(
    [ValidateSet('PowerShell', 'Terminal', 'Komorebi', 'OhMyPosh', 'Aplicaciones', 'YASB')]
    [string[]]$Componentes,
    [switch]$Todo
)

$ErrorActionPreference = 'Stop'
$Raiz = Split-Path -Parent $PSScriptRoot
$ComponentesDisponibles = @('Aplicaciones', 'PowerShell', 'Terminal', 'Komorebi', 'OhMyPosh', 'YASB')
. (Join-Path $PSScriptRoot 'modulos\yasb.ps1')

function Escribir-Estado([string]$Mensaje) {
    Write-Host '  ✓ ' -ForegroundColor Green -NoNewline
    Write-Host $Mensaje -ForegroundColor Gray
}

function Escribir-Aviso([string]$Mensaje) {
    Write-Host '  ! ' -ForegroundColor Yellow -NoNewline
    Write-Host $Mensaje -ForegroundColor Gray
}

function Escribir-ErrorLocal([string]$Mensaje) {
    Write-Host '  × ' -ForegroundColor Red -NoNewline
    Write-Host $Mensaje -ForegroundColor Gray
}

function Preguntar-SiNo {
    param([Parameter(Mandatory)][string]$Pregunta)

    while ($true) {
        Write-Host '  ? ' -ForegroundColor Cyan -NoNewline
        $Respuesta = (Read-Host "$Pregunta [S/N]").Trim().ToLowerInvariant()

        if ($Respuesta -in @('s', 'si', 'sí', 'y', 'yes')) { return $true }
        if ($Respuesta -in @('n', 'no')) { return $false }
        Escribir-Aviso 'Respuesta no válida. Escribe S o N.'
    }
}

function Seleccionar-Modo {
    Write-Host ''
    Write-Host '  ¿Qué tipo de arranque quieres seleccionar?' -ForegroundColor White
    Write-Host '    [T] Total   - Instalar y configurar todos los componentes.' -ForegroundColor Cyan
    Write-Host '    [P] Parcial - Preguntar por cada componente.' -ForegroundColor Cyan

    while ($true) {
        Write-Host '  › ' -ForegroundColor DarkCyan -NoNewline
        $Respuesta = (Read-Host 'Selecciona Total o Parcial [T/P]').Trim().ToLowerInvariant()

        if ($Respuesta -in @('t', 'total')) { return 'Total' }
        if ($Respuesta -in @('p', 'parcial')) { return 'Parcial' }
        Escribir-Aviso 'Opción no válida. Escribe T o P.'
    }
}

function Seleccionar-VersionYasb {
    Write-Host ''
    Write-Host '  ¿Qué versión de YASB quieres instalar o actualizar?' -ForegroundColor White
    Write-Host '    [2] YASB v2 - estable, mantenimiento LTS.' -ForegroundColor Cyan
    Write-Host '    [3] YASB v3 - desarrollo; módulo todavía no integrado.' -ForegroundColor DarkGray

    while ($true) {
        Write-Host '  › ' -ForegroundColor DarkCyan -NoNewline
        $Respuesta = (Read-Host 'Selecciona la versión [2/3]').Trim()

        if ($Respuesta -eq '2') { return 2 }
        if ($Respuesta -eq '3') {
            Escribir-Aviso 'YASB v3 todavía no está implementado. No se modificará ni instalará ninguna versión.'
            return $null
        }

        Escribir-Aviso 'Opción no válida. Escribe 2 o 3.'
    }
}

function Copiar-ConRespaldo([string]$Origen, [string]$Destino) {
    if (-not (Test-Path -LiteralPath $Origen -PathType Leaf)) { throw "No existe el archivo de origen: $Origen" }

    $Directorio = Split-Path -Parent $Destino
    if (-not (Test-Path -LiteralPath $Directorio)) {
        New-Item -ItemType Directory -Path $Directorio -Force | Out-Null
    }

    if (Test-Path -LiteralPath $Destino -PathType Leaf) {
        $HashOrigen = (Get-FileHash -LiteralPath $Origen -Algorithm SHA256).Hash
        $HashDestino = (Get-FileHash -LiteralPath $Destino -Algorithm SHA256).Hash
        if ($HashOrigen -eq $HashDestino) {
            Escribir-Estado "Sin cambios: $Destino"
            return
        }

        $Respaldo = "$Destino.copia.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Copy-Item -LiteralPath $Destino -Destination $Respaldo
        Escribir-Estado "Copia de seguridad: $Respaldo"
    }

    Copy-Item -LiteralPath $Origen -Destination $Destino -Force
    Escribir-Estado "Instalado: $Destino"
}

function Instalar-Aplicaciones {
    $Winget = Get-Command winget -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $Winget) { throw 'WinGet no está disponible. Instala App Installer desde Microsoft Store.' }

    $Manifiesto = Get-Content -LiteralPath (Join-Path $Raiz 'paquetes\aplicaciones.json') -Raw | ConvertFrom-Json
    foreach ($Aplicacion in $Manifiesto.aplicaciones) {
        Write-Host ([Environment]::NewLine + "  › $($Aplicacion.nombre) ($($Aplicacion.id))") -ForegroundColor Cyan

        & $Winget.Source list --id $Aplicacion.id --exact --accept-source-agreements --disable-interactivity *> $null
        $CodigoConsulta = $LASTEXITCODE

        if ($CodigoConsulta -eq 0) {
            Escribir-Estado 'Ya está instalada; se omite.'
            continue
        }

        if ($CodigoConsulta -ne -1978335212) {
            throw "No se pudo determinar si $($Aplicacion.id) está instalada. Código WinGet: $CodigoConsulta."
        }

        & $Winget.Source install --id $Aplicacion.id --exact --source winget --accept-package-agreements --accept-source-agreements
        $CodigoInstalacion = $LASTEXITCODE
        if ($CodigoInstalacion -ne 0) {
            throw "WinGet no pudo instalar $($Aplicacion.id). Código: $CodigoInstalacion."
        }

        Escribir-Estado "Aplicación instalada: $($Aplicacion.nombre)"
    }
}

function Instalar-ModulosPowerShell {
    if (-not (Get-Command Install-Module -ErrorAction SilentlyContinue)) {
        throw 'Install-Module no está disponible. Comprueba PowerShellGet.'
    }

    $Manifiesto = Get-Content -LiteralPath (Join-Path $Raiz 'paquetes\modulos-powershell.json') -Raw | ConvertFrom-Json
    foreach ($Modulo in $Manifiesto.modulos) {
        if (Get-Module -ListAvailable -Name $Modulo.nombre) {
            Escribir-Estado "Módulo disponible: $($Modulo.nombre)"
            continue
        }

        Install-Module -Name $Modulo.nombre -Repository $Manifiesto.repositorio -Scope CurrentUser -Force -AllowClobber
        if (-not (Get-Module -ListAvailable -Name $Modulo.nombre)) {
            throw "No se pudo instalar el módulo $($Modulo.nombre)."
        }

        Escribir-Estado "Módulo instalado: $($Modulo.nombre)"
    }
}

function Instalar-PowerShell {
    $Destino = $PROFILE.CurrentUserCurrentHost
    if ([string]::IsNullOrWhiteSpace($Destino)) {
        throw 'No se pudo determinar la ruta del perfil actual de PowerShell.'
    }

    Copiar-ConRespaldo (Join-Path $Raiz 'windows\powershell\Microsoft.PowerShell_profile.ps1') $Destino
    Instalar-ModulosPowerShell

    $DirectorioLocal = Join-Path $HOME '.config\dotfiles'
    $Ejemplo = Join-Path $DirectorioLocal 'perfil.local.ejemplo.ps1'
    if (-not (Test-Path -LiteralPath $Ejemplo)) {
        if (-not (Test-Path -LiteralPath $DirectorioLocal)) {
            New-Item -ItemType Directory -Path $DirectorioLocal -Force | Out-Null
        }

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
    $Candidatos = @(
        (Join-Path $DirectorioEmpaquetado 'settings.json'),
        (Join-Path $DirectorioDesempaquetado 'settings.json')
    )

    $Destino = $Candidatos | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
    if (-not $Destino) {
        $Paquete = $null
        if (Get-Command Get-AppxPackage -ErrorAction SilentlyContinue) {
            $Paquete = Get-AppxPackage -Name Microsoft.WindowsTerminal -ErrorAction SilentlyContinue
        }

        if ($Paquete) {
            $Destino = Join-Path $DirectorioEmpaquetado 'settings.json'
        }
        else {
            $Destino = Join-Path $DirectorioDesempaquetado 'settings.json'
        }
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

if ($Todo) {
    $Seleccionados = $ComponentesDisponibles
}
elseif ($PSBoundParameters.ContainsKey('Componentes')) {
    $Seleccionados = @($Componentes | Select-Object -Unique)
}
else {
    Write-Host ''
    Write-Host '  NINEPLUS / DOTFILES' -ForegroundColor White
    Write-Host '  INSTALADOR DE COMPONENTES' -ForegroundColor Cyan
    $Modo = Seleccionar-Modo
    $Seleccionados = @()

    if ($Modo -eq 'Total') {
        $Seleccionados = $ComponentesDisponibles
        $VersionYasb = Seleccionar-VersionYasb
        if ($null -eq $VersionYasb -or $VersionYasb -ne 2) {
            $Seleccionados = @($Seleccionados | Where-Object { $_ -ne 'YASB' })
        }
    }
    else {
        $Preguntas = @(
            [PSCustomObject]@{ Id = 'Aplicaciones'; Texto = '¿Quieres instalar las aplicaciones pendientes del manifiesto?' },
            [PSCustomObject]@{ Id = 'PowerShell'; Texto = '¿Quieres aplicar el perfil y los módulos de PowerShell?' },
            [PSCustomObject]@{ Id = 'Terminal'; Texto = '¿Quieres aplicar la configuración de Windows Terminal?' },
            [PSCustomObject]@{ Id = 'Komorebi'; Texto = '¿Quieres instalar y configurar Komorebi y WHKD?' },
            [PSCustomObject]@{ Id = 'OhMyPosh'; Texto = '¿Quieres aplicar el tema de Oh My Posh?' },
            [PSCustomObject]@{ Id = 'YASB'; Texto = '¿Quieres instalar o actualizar YASB?' }
        )

        foreach ($Modulo in $Preguntas) {
            if (-not (Preguntar-SiNo -Pregunta $Modulo.Texto)) {
                Escribir-Aviso "$($Modulo.Id): omitido."
                continue
            }

            if ($Modulo.Id -eq 'YASB') {
                $VersionYasb = Seleccionar-VersionYasb
                if ($null -eq $VersionYasb) { continue }
                if ($VersionYasb -ne 2) { continue }
            }

            $Seleccionados += $Modulo.Id
        }
    }
}

$Seleccionados = @($Seleccionados | Select-Object -Unique)
if (-not $Seleccionados -or $Seleccionados.Count -eq 0) {
    Write-Host ''
    Escribir-Aviso 'No se seleccionaron componentes.'
    return
}

Write-Host ''
Write-Host "  Componentes seleccionados: $($Seleccionados -join ', ')" -ForegroundColor Cyan

$OrdenInstalacion = @('Aplicaciones', 'PowerShell', 'Terminal', 'Komorebi', 'OhMyPosh', 'YASB')
$Errores = [System.Collections.Generic.List[string]]::new()

foreach ($Componente in $OrdenInstalacion) {
    if ($Componente -notin $Seleccionados) { continue }

    Write-Host ([Environment]::NewLine + "  ╭─ $Componente ") -ForegroundColor DarkCyan
    try {
        switch ($Componente) {
            'Aplicaciones' { Instalar-Aplicaciones }
            'PowerShell'   { Instalar-PowerShell }
            'Terminal'     { Instalar-Terminal }
            'Komorebi'     { Instalar-Komorebi }
            'OhMyPosh'     { Instalar-OhMyPosh }
            'YASB'         { Instalar-YasbV2 -Raiz $Raiz }
        }
        Write-Host '  └─ Completado' -ForegroundColor Green
    }
    catch {
        Escribir-ErrorLocal $_.Exception.Message
        $Errores.Add("$($Componente): $($_.Exception.Message)")
        Write-Host '  └─ Con incidencias' -ForegroundColor Red
    }
}

Write-Host ''
if ($Errores.Count -gt 0) {
    Escribir-ErrorLocal "Proceso terminado con $($Errores.Count) componente(s) con incidencias."
    foreach ($ErrorComponente in $Errores) {
        Write-Host "    • $ErrorComponente" -ForegroundColor Red
    }
    exit 1
}

Escribir-Estado 'Todos los componentes seleccionados han terminado.'
Write-Host '  Abre una nueva terminal si alguna aplicación o variable de entorno lo requiere.' -ForegroundColor Cyan

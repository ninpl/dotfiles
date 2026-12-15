#requires -Version 5.1
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$script:WingetId = 'Microsoft.PowerShell'
$script:WingetPath = $null

try {
    # Fuerza UTF-8 para conservar los símbolos en Windows Terminal y Windows PowerShell 5.1.
    $Utf8 = New-Object System.Text.UTF8Encoding($false)
    [Console]::OutputEncoding = $Utf8
    $OutputEncoding = $Utf8
} catch {
    # Algunos hosts no permiten cambiar la codificación de la consola.
}

function Escribir-Estado {
    param(
        [ValidateSet('info', 'ok', 'aviso', 'error')]
        [string]$Tipo,
        [Parameter(Mandatory)]
        [string]$Mensaje
    )

    $Estilo = switch ($Tipo) {
        'info'  { @{ Icono = '›'; Color = 'Cyan' } }
        'ok'    { @{ Icono = '✓'; Color = 'Green' } }
        'aviso' { @{ Icono = '!'; Color = 'Yellow' } }
        'error' { @{ Icono = '×'; Color = 'Red' } }
    }

    Write-Host "  $($Estilo.Icono) " -ForegroundColor $Estilo.Color -NoNewline
    Write-Host $Mensaje -ForegroundColor Gray
}

function Escribir-Centrada {
    param(
        [Parameter(Mandatory)]
        [string]$Texto,
        [ConsoleColor]$Color = 'White'
    )

    $Ancho = 52
    $Izquierda = [Math]::Max(0, [Math]::Floor(($Ancho - $Texto.Length) / 2))
    $Derecha = [Math]::Max(0, $Ancho - $Izquierda - $Texto.Length)

    Write-Host ("  │" + (' ' * $Izquierda)) -ForegroundColor DarkCyan -NoNewline
    Write-Host $Texto -ForegroundColor $Color -NoNewline
    Write-Host ((' ' * $Derecha) + '│') -ForegroundColor DarkCyan
}

function Mostrar-Cabecera {
    Write-Host ''
    Write-Host ('  ╭' + ('─' * 52) + '╮') -ForegroundColor DarkCyan
    Write-Host ('  │' + (' ' * 52) + '│') -ForegroundColor DarkCyan
    Escribir-Centrada -Texto 'NINEPLUS / DOTFILES' -Color White
    Escribir-Centrada -Texto 'INICIALIZACIÓN DEL ENTORNO' -Color Cyan
    Escribir-Centrada -Texto 'PREPARANDO POWERSHELL 7' -Color DarkGray
    Write-Host ('  │' + (' ' * 52) + '│') -ForegroundColor DarkCyan
    Write-Host ('  ╰' + ('─' * 52) + '╯') -ForegroundColor DarkCyan
    Write-Host ''
}

function Obtener-PowerShell {
    $Candidatos = [System.Collections.Generic.List[string]]::new()

    $Comando = Get-Command pwsh -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($Comando) { $Candidatos.Add($Comando.Source) }

    foreach ($Ruta in @(
        (Join-Path $env:ProgramFiles 'PowerShell\7\pwsh.exe'),
        (Join-Path $env:LOCALAPPDATA 'Programs\PowerShell\7\pwsh.exe')
    )) {
        if ((Test-Path -LiteralPath $Ruta -PathType Leaf) -and ($Ruta -notin $Candidatos)) {
            $Candidatos.Add($Ruta)
        }
    }

    foreach ($Ruta in $Candidatos) {
        $Salida = & $Ruta -NoLogo -NoProfile -Command '$PSVersionTable.PSVersion.ToString()' 2>$null
        $Codigo = $LASTEXITCODE
        if ($Codigo -ne 0 -or -not $Salida) { continue }

        $Version = ([string]($Salida | Select-Object -First 1)).Trim()
        try {
            $VersionParseada = [version]$Version
            if ($VersionParseada.Major -lt 7) { continue }
        }
        catch {
            continue
        }

        return [PSCustomObject]@{
            Ruta    = $Ruta
            Version = $Version
        }
    }

    return $null
}

function Invocar-WinGet {
    param(
        [Parameter(Mandatory)]
        [ValidateSet('install', 'upgrade')]
        [string]$Operacion
    )

    $Argumentos = @(
        $Operacion,
        '--id', $script:WingetId,
        '--exact',
        '--source', 'winget',
        '--accept-package-agreements',
        '--accept-source-agreements'
    )

    Write-Host ''
    Escribir-Estado -Tipo info -Mensaje 'WinGet está ejecutando la operación. El progreso aparecerá debajo.'
    Write-Host ''

    & $script:WingetPath @Argumentos
    $Codigo = $LASTEXITCODE

    if ($Codigo -ne 0) {
        throw "WinGet terminó con el código $Codigo."
    }
}

try {
    Mostrar-Cabecera

    if ($env:OS -ne 'Windows_NT') {
        throw 'Este instalador solo está preparado para Windows.'
    }

    $script:Winget = Get-Command winget -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1

    if (-not $script:Winget) {
        throw 'WinGet no está disponible. Instala o actualiza App Installer desde Microsoft Store y vuelve a ejecutar este archivo.'
    }

    $script:WingetPath = $script:Winget.Source

    Escribir-Estado -Tipo ok -Mensaje 'Windows detectado.'
    Escribir-Estado -Tipo ok -Mensaje 'WinGet disponible.'

    Write-Progress -Activity 'NINPL / DOTFILES' -Status 'Comprobando PowerShell 7...' -PercentComplete 25

    $Instalacion = Obtener-PowerShell

    if (-not $Instalacion) {
        Escribir-Estado -Tipo info -Mensaje 'PowerShell 7 no está instalado.'
        Escribir-Estado -Tipo info -Mensaje 'Se instalará la versión estable más reciente disponible en WinGet.'

        Write-Progress -Activity 'NINPL / DOTFILES' -Status 'Instalando PowerShell 7...' -PercentComplete 55
        Invocar-WinGet -Operacion 'install'
    }
    else {
        Escribir-Estado -Tipo ok -Mensaje "PowerShell 7 detectado: $($Instalacion.Version)"
        Write-Progress -Activity 'NINPL / DOTFILES' -Status 'Consultando actualizaciones...' -PercentComplete 45

        $SalidaActualizaciones = & $script:WingetPath list --id $script:WingetId --exact --upgrade-available --accept-source-agreements --disable-interactivity 2>&1 | Out-String
        $CodigoConsulta = $LASTEXITCODE

        if ($CodigoConsulta -eq -1978335212) {
            Escribir-Estado -Tipo ok -Mensaje 'No hay una actualización aplicable en WinGet.'
        }
        elseif ($CodigoConsulta -ne 0) {
            throw "No se pudo consultar WinGet. Código: $CodigoConsulta."
        }
        elseif ($SalidaActualizaciones -match [regex]::Escape($script:WingetId)) {
            if ($PSVersionTable.PSVersion.Major -ge 6) {
                throw 'Hay una actualización, pero este archivo se está ejecutando dentro de PowerShell 7. Cierra esa sesión y vuelve a ejecutarlo desde powershell.exe (Windows PowerShell 5.1).'
            }

            Escribir-Estado -Tipo info -Mensaje 'Hay una actualización disponible.'
            Write-Progress -Activity 'NINPL / DOTFILES' -Status 'Actualizando PowerShell 7...' -PercentComplete 60
            Invocar-WinGet -Operacion 'upgrade'
        }
        else {
            Escribir-Estado -Tipo aviso -Mensaje 'WinGet no devolvió una actualización para el identificador solicitado. Se conserva la versión instalada.'
        }
    }

    Write-Progress -Activity 'NINPL / DOTFILES' -Status 'Verificando instalación...' -PercentComplete 90
    $InstalacionFinal = Obtener-PowerShell
    Write-Progress -Activity 'NINPL / DOTFILES' -Completed

    Write-Host ''
    if (-not $InstalacionFinal) {
        throw 'PowerShell 7 sigue sin estar disponible después de la operación de WinGet. No se puede continuar con el instalador.'
    }

    Escribir-Estado -Tipo ok -Mensaje "PowerShell disponible: $($InstalacionFinal.Version)"
    Escribir-Estado -Tipo info -Mensaje 'Iniciando el asistente de instalación...'

    $RutaInstalador = Join-Path $PSScriptRoot 'arranque\instalar.ps1'
    if (-not (Test-Path -LiteralPath $RutaInstalador -PathType Leaf)) {
        throw "No se encontró el instalador principal: $RutaInstalador"
    }

    Write-Host ''
    & $InstalacionFinal.Ruta -NoLogo -NoProfile -File $RutaInstalador
    $CodigoInstalador = $LASTEXITCODE

    if ($CodigoInstalador -ne 0) {
        throw "El instalador terminó con el código $CodigoInstalador."
    }

    Write-Host ''
    Write-Host '  Proceso finalizado.' -ForegroundColor Cyan
    Write-Host ''
    exit 0
}
catch {
    Write-Progress -Activity 'NINPL / DOTFILES' -Completed
    Write-Host ''
    Escribir-Estado -Tipo error -Mensaje $_.Exception.Message
    Write-Host ''
    exit 1
}

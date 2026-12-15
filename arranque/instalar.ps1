#requires -Version 7.0
[CmdletBinding()]
param(
    [ValidateSet('Total', 'Parcial')]
    [string]$Modo
)

$ErrorActionPreference = 'Stop'
$Raiz = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'modulos\yasb.ps1')

function Escribir-Estado {
    param(
        [ValidateSet('info', 'ok', 'aviso', 'error')]
        [string]$Tipo,
        [Parameter(Mandatory)][string]$Mensaje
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

function Seleccionar-Modo {
    Write-Host ''
    Write-Host '  ¿Qué tipo de arranque quieres seleccionar?' -ForegroundColor White
    Write-Host '    [T] Total   - Resolver todas las acciones pendientes.' -ForegroundColor Cyan
    Write-Host '    [P] Parcial - Preguntar antes de cada acción necesaria.' -ForegroundColor Cyan

    while ($true) {
        Write-Host '  › ' -ForegroundColor DarkCyan -NoNewline
        $Answer = (Read-Host 'Selecciona Total o Parcial [T/P]').Trim().ToLowerInvariant()

        if ($Answer -in @('t', 'total')) { return 'Total' }
        if ($Answer -in @('p', 'parcial')) { return 'Parcial' }

        Escribir-Estado -Tipo aviso -Mensaje 'Opción no válida. Escribe T o P.'
    }
}

try {
    Write-Host ''
    Write-Host '  ╭────────────────────────────────────────────╮' -ForegroundColor DarkCyan
    Write-Host '  │            NINEPLUS / DOTFILES             │' -ForegroundColor DarkCyan
    Write-Host '  │              INSTALADOR                   │' -ForegroundColor DarkCyan
    Write-Host '  ╰────────────────────────────────────────────╯' -ForegroundColor DarkCyan

    if ($env:OS -ne 'Windows_NT') {
        throw 'Este instalador está preparado para Windows.'
    }

    if ([string]::IsNullOrWhiteSpace($Modo)) {
        $Modo = Seleccionar-Modo
    }

    Write-Host ''
    Escribir-Estado -Tipo info -Mensaje "Modo seleccionado: $Modo."
    Escribir-Estado -Tipo info -Mensaje 'Analizando el estado de YASB v2...'

    $Diagnostico = Get-YasbDiagnosis -Root $Raiz
    Show-YasbDiagnosis -Diagnosis $Diagnostico

    if (-not $Diagnostico.Accion) {
        if ($Diagnostico.Bloqueo) {
            Escribir-Estado -Tipo aviso -Mensaje 'No se realizará ninguna modificación.'
        }
        else {
            Escribir-Estado -Tipo ok -Mensaje 'No hay acciones pendientes.'
        }
    }
    else {
        $Ejecutar = $true

        if ($Modo -eq 'Parcial') {
            $Ejecutar = Confirm-YasbAction -Action $Diagnostico.Accion -Diagnosis $Diagnostico
        }

        if ($Ejecutar) {
            Invoke-YasbAction -Action $Diagnostico.Accion -Diagnosis $Diagnostico
        }
        else {
            Escribir-Estado -Tipo aviso -Mensaje 'Acción omitida por el usuario.'
        }
    }

    Show-YasbFirstRunInfo -Diagnosis $Diagnostico

    Write-Host ''
    Escribir-Estado -Tipo ok -Mensaje 'Proceso finalizado.'
    Write-Host ''

    if ($Diagnostico.Bloqueo -and -not $Diagnostico.Accion) { exit 1 }
    exit 0
}
catch {
    Write-Host ''
    Escribir-Estado -Tipo error -Mensaje $_.Exception.Message
    Write-Host ''
    exit 1
}

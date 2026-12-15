#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$Raiz = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'modulos\yasb.ps1')

function Confirmar-Actualizacion {
    while ($true) {
        Write-Host '  ? ' -ForegroundColor Cyan -NoNewline
        $Answer = (Read-Host '¿Quieres aplicar esta actualización? [S/N]').Trim().ToLowerInvariant()

        if ($Answer -in @('s', 'si', 'sí', 'y', 'yes')) { return $true }
        if ($Answer -in @('n', 'no')) { return $false }

        Write-Host '  ! Responde S o N.' -ForegroundColor Yellow
    }
}

try {
    Write-Host ''
    Write-Host '  NINEPLUS / DOTFILES :: ACTUALIZACIÓN' -ForegroundColor Cyan
    Write-Host '  Analizando el estado de YASB v2...' -ForegroundColor DarkGray

    $Diagnostico = Get-YasbDiagnosis -Root $Raiz
    Show-YasbDiagnosis -Diagnosis $Diagnostico

    if ($Diagnostico.Accion -eq 'Actualizar') {
        if (Confirmar-Actualizacion) {
            Invoke-YasbAction -Action 'Actualizar' -Diagnosis $Diagnostico
        }
        else {
            Write-Host '  ! Actualización omitida.' -ForegroundColor Yellow
        }
    }
    elseif ($Diagnostico.Accion -eq 'Instalar') {
        Write-Host '  › YASB no está instalado. Este script solo actualiza instalaciones existentes; usa iniciar.ps1 para instalarlo.' -ForegroundColor DarkGray
    }
    elseif ($Diagnostico.Bloqueo) {
        Write-Host "  ! $($Diagnostico.Bloqueo)" -ForegroundColor Yellow
        exit 1
    }
    else {
        Write-Host '  ✓ YASB no necesita actualización.' -ForegroundColor Green
    }

    Write-Host ''
    Write-Host '  Proceso finalizado.' -ForegroundColor Cyan
    exit 0
}
catch {
    Write-Host ''
    Write-Host "  × $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ''
    exit 1
}

#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Continue'
$Raiz = Split-Path -Parent $PSScriptRoot
$Errores = 0
. (Join-Path $PSScriptRoot 'modulos\yasb.ps1')

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { throw 'WinGet no está disponible.' }
$Manifiesto = Get-Content -LiteralPath (Join-Path $Raiz 'paquetes\aplicaciones.json') -Raw | ConvertFrom-Json
foreach ($Aplicacion in $Manifiesto.aplicaciones) {
    Write-Host "`n[INFO] Actualizando $($Aplicacion.nombre)..."
    & winget upgrade --id $Aplicacion.id --exact --source winget --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) { Write-Warning "No se pudo actualizar $($Aplicacion.id). Puede no estar instalado o no tener una actualización disponible."; $Errores++ }
}

try {
    Actualizar-YasbV2 -Raiz $Raiz
}
catch {
    Write-Warning "No se pudo actualizar YASB v2: $($_.Exception.Message)"
    $Errores++
}

$ManifiestoModulos = Get-Content -LiteralPath (Join-Path $Raiz 'paquetes\modulos-powershell.json') -Raw | ConvertFrom-Json
foreach ($Modulo in $ManifiestoModulos.modulos) {
    if (-not (Get-Module -ListAvailable -Name $Modulo.nombre)) { Write-Host "[OMITIDO] $($Modulo.nombre) no está instalado."; continue }
    try { Update-Module -Name $Modulo.nombre -Force -ErrorAction Stop; Write-Host "[OK] Módulo actualizado: $($Modulo.nombre)" -ForegroundColor Green }
    catch { Write-Warning "No se pudo actualizar $($Modulo.nombre): $($_.Exception.Message)"; $Errores++ }
}

if ($Errores -gt 0) { Write-Warning "Actualización terminada con $Errores incidencias."; exit 1 }
Write-Host "`nActualización finalizada." -ForegroundColor Cyan

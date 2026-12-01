[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$env:KOMOREBI_CONFIG_HOME = Join-Path $HOME '.config\komorebi'
if (-not (Get-Command komorebic -ErrorAction SilentlyContinue)) { throw 'Komorebi no está instalado o no está disponible en PATH.' }
if (Get-Process -Name komorebi -ErrorAction SilentlyContinue) { Write-Host '[OK] Komorebi ya está en ejecución.' -ForegroundColor Green; return }
& komorebic start --await-configuration
if ($LASTEXITCODE -ne 0) { throw "Komorebi no pudo iniciarse. Código: $LASTEXITCODE" }
Write-Host '[OK] Komorebi iniciado.' -ForegroundColor Green

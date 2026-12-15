[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$Raiz = Split-Path -Parent $PSScriptRoot
$Errores = New-Object System.Collections.Generic.List[string]
$CantidadJson = 0
$CantidadPowerShell = 0
$CantidadSkills = 0

function Registrar-Error([string]$Mensaje) { [void]$script:Errores.Add($Mensaje) }

$RutasObligatorias = @(
    'AGENTS.md', 'CLAUDE.md', '.agents/CONTEXTO_TECNICO.md', '.github/copilot-instructions.md',
    'iniciar.ps1',
    'arranque\instalar.ps1', 'arranque\actualizar.ps1', 'arranque\iniciar-komorebi.ps1', 'arranque\modulos\yasb.ps1',
    'paquetes\aplicaciones.json', 'paquetes\modulos-powershell.json', 'paquetes\fuentes.json', 'paquetes\yasb.json',
    'windows\komorebi\komorebi.ps1', 'windows\komorebi\komorebi.generado.ps1',
    'windows\oh-my-posh\n9p.omp.json',
    'windows\powershell\Microsoft.PowerShell_profile.ps1', 'windows\powershell\perfil.local.ejemplo.ps1',
    'windows\terminal\settings.json', 'windows\whkd\whkdrc',
    'pruebas\validar.ps1', '.github\workflows\validar.yml'
)
foreach ($Ruta in $RutasObligatorias) { if (-not (Test-Path -LiteralPath (Join-Path $Raiz $Ruta) -PathType Leaf)) { Registrar-Error "Falta el archivo obligatorio: $Ruta" } }
if (Test-Path -LiteralPath (Join-Path $Raiz 'arranque\preparar-powershell.ps1')) { Registrar-Error 'El bootstrap inicial debe estar en la raíz como iniciar.ps1.' }

foreach ($Archivo in (Get-ChildItem -LiteralPath $Raiz -Recurse -File -Filter '*.json')) {
    try { [void](Get-Content -LiteralPath $Archivo.FullName -Raw | ConvertFrom-Json -ErrorAction Stop); $CantidadJson++ }
    catch { Registrar-Error "JSON no válido ($($Archivo.FullName)): $($_.Exception.Message)" }
}

$ArchivosPowerShell = Get-ChildItem -LiteralPath $Raiz -Recurse -File -Filter '*.ps1'
foreach ($Archivo in $ArchivosPowerShell) {
    $Tokens = $null; $ErroresSintaxis = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($Archivo.FullName, [ref]$Tokens, [ref]$ErroresSintaxis)
    if ($ErroresSintaxis.Count -gt 0) { foreach ($ErrorSintaxis in $ErroresSintaxis) { Registrar-Error "PowerShell no válido ($($Archivo.FullName), línea $($ErrorSintaxis.Extent.StartLineNumber)): $($ErrorSintaxis.Message)" } }
    else { $CantidadPowerShell++ }
}

$ArchivoKomorebi = Get-Content -LiteralPath (Join-Path $Raiz 'windows\komorebi\komorebi.ps1') -Raw
if ($ArchivoKomorebi -notmatch 'komorebi\.generado\.ps1') { Registrar-Error 'komorebi.ps1 no referencia su configuración generada.' }
$ArchivoWhkd = Get-Content -LiteralPath (Join-Path $Raiz 'windows\whkd\whkdrc') -Raw
if ($ArchivoWhkd -match 'swhkd' -or $ArchivoWhkd -notmatch 'whkd\.exe') { Registrar-Error 'WHKD contiene una referencia de proceso incorrecta.' }

$ManifiestoAplicaciones = Get-Content -LiteralPath (Join-Path $Raiz 'paquetes\aplicaciones.json') -Raw | ConvertFrom-Json
$Identificadores = @($ManifiestoAplicaciones.aplicaciones | ForEach-Object { $_.id })
if ($Identificadores.Count -ne (@($Identificadores | Select-Object -Unique)).Count) { Registrar-Error 'Hay identificadores WinGet duplicados.' }
if (@($ManifiestoAplicaciones.aplicaciones | Where-Object { [string]::IsNullOrWhiteSpace($_.id) }).Count -gt 0) { Registrar-Error 'Hay aplicaciones sin identificador WinGet.' }

$ManifiestoYasb = Get-Content -LiteralPath (Join-Path $Raiz 'paquetes\yasb.json') -Raw | ConvertFrom-Json
if ($ManifiestoYasb.aplicacion.identificadorWinGet -ne 'AmN.yasb') { Registrar-Error 'El identificador WinGet de YASB no coincide con el paquete oficial.' }
if ([int]$ManifiestoYasb.aplicacion.versionMayor -ne 2) { Registrar-Error 'La integración actual debe mantener YASB en la rama mayor v2.' }
if ($ManifiestoYasb.aplicacion.repositorioGitHub -ne 'amnweb/yasb') { Registrar-Error 'El repositorio oficial de YASB no coincide con el manifiesto.' }

$ContenidoInstalador = Get-Content -LiteralPath (Join-Path $Raiz 'arranque\instalar.ps1') -Raw
if ($ContenidoInstalador -notmatch 'Seleccionar-Modo' -or $ContenidoInstalador -notmatch 'Total' -or $ContenidoInstalador -notmatch 'Parcial') { Registrar-Error 'El instalador debe ofrecer los modos Total y Parcial.' }
if ($ContenidoInstalador -notmatch 'Seleccionar-VersionYasb') { Registrar-Error 'El instalador no pregunta la versión principal de YASB.' }
if ($ContenidoInstalador -notmatch 'Instalar-YasbV2') { Registrar-Error 'El instalador no invoca el módulo de YASB v2.' }

$ContenidoInicio = Get-Content -LiteralPath (Join-Path $Raiz 'iniciar.ps1') -Raw
if ($ContenidoInicio -notmatch 'arranque\\instalar\.ps1' -or $ContenidoInicio -notmatch 'InstalacionFinal\.Ruta') { Registrar-Error 'iniciar.ps1 debe lanzar el asistente mediante PowerShell 7.' }
$ContenidoActualizador = Get-Content -LiteralPath (Join-Path $Raiz 'arranque\\actualizar.ps1') -Raw
if ($ContenidoActualizador -notmatch 'Actualizar-YasbV2') { Registrar-Error 'El actualizador no invoca la gestión de YASB v2.' }

$ArchivosCompartidos = Get-ChildItem -LiteralPath (Join-Path $Raiz 'windows') -Recurse -File | Where-Object { $_.Name -ne 'perfil.local.ejemplo.ps1' }
$PatronLocal = '(?i)([A-Z]:\\Users\\[^\\\s]+|[A-Z]:\\dev(?:\\|$)|\b\d{1,3}(?:\.\d{1,3}){3}\b|\bssh\s+\w+@)'
foreach ($Archivo in $ArchivosCompartidos) {
    $Contenido = Get-Content -LiteralPath $Archivo.FullName -Raw
    if ($Contenido -match $PatronLocal) { Registrar-Error "Hay una ruta o dato de equipo en una configuración compartida: $($Archivo.FullName)" }
}

$Skills = @(
    'dotfiles-arquitectura', 'dotfiles-powershell', 'dotfiles-terminal', 'dotfiles-komorebi',
    'dotfiles-paquetes', 'dotfiles-instalacion', 'dotfiles-seguridad', 'dotfiles-pruebas'
)
foreach ($Skill in $Skills) {
    $RutaOrigen = Join-Path $Raiz ".agents/skills/$Skill/SKILL.md"
    $RutaEspejo = Join-Path $Raiz ".claude/skills/$Skill/SKILL.md"
    if (-not (Test-Path -LiteralPath $RutaOrigen -PathType Leaf)) { Registrar-Error "Falta la skill principal: $RutaOrigen"; continue }
    if (-not (Test-Path -LiteralPath $RutaEspejo -PathType Leaf)) { Registrar-Error "Falta la copia de Claude: $RutaEspejo"; continue }
    $HashOrigen = (Get-FileHash -LiteralPath $RutaOrigen -Algorithm SHA256).Hash
    $HashEspejo = (Get-FileHash -LiteralPath $RutaEspejo -Algorithm SHA256).Hash
    if ($HashOrigen -ne $HashEspejo) { Registrar-Error "Las copias de la skill no coinciden: $Skill"; continue }
    $ContenidoSkill = Get-Content -LiteralPath $RutaOrigen -Raw
    if (-not $ContenidoSkill.Contains("name: $Skill")) { Registrar-Error "El nombre declarado no coincide con la carpeta de la skill: $Skill"; continue }
    if ($ContenidoSkill -notmatch '(?m)^description:\s*\S') { Registrar-Error "La skill no declara una descripción: $Skill"; continue }
    $CantidadSkills++
}

$TextoReadme = Get-Content -LiteralPath (Join-Path $Raiz 'README.md') -Raw
$ReferenciasLocales = [regex]::Matches($TextoReadme, '(?:href|src)="(\./[^"]+)"|\]\((\./[^)#]+)\)')
foreach ($Referencia in $ReferenciasLocales) {
    if ($Referencia.Groups[1].Success) { $RutaRelativa = $Referencia.Groups[1].Value } else { $RutaRelativa = $Referencia.Groups[2].Value }
    $RutaSistema = $RutaRelativa.Replace('/', '\')
    if (-not (Test-Path -LiteralPath (Join-Path $Raiz $RutaSistema))) { Registrar-Error "Enlace local roto en README: $RutaRelativa" }
}

if ($Errores.Count -gt 0) { foreach ($ErrorValidacion in $Errores) { Write-Host "[ERROR] $ErrorValidacion" -ForegroundColor Red }; exit 1 }
Write-Host "[OK] JSON válidos: $CantidadJson" -ForegroundColor Green
Write-Host "[OK] Scripts PowerShell sin errores de sintaxis: $CantidadPowerShell" -ForegroundColor Green
Write-Host '[OK] Archivos obligatorios y referencias de Komorebi' -ForegroundColor Green
Write-Host '[OK] Configuración WHKD coherente' -ForegroundColor Green
Write-Host '[OK] Manifiesto WinGet sin identificadores duplicados' -ForegroundColor Green
Write-Host '[OK] Configuraciones compartidas sin rutas locales detectadas' -ForegroundColor Green
Write-Host '[OK] Enlaces locales del README' -ForegroundColor Green
Write-Host "[OK] Skills completas y sincronizadas: $CantidadSkills" -ForegroundColor Green

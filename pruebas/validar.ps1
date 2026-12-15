[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$Raiz = Split-Path -Parent $PSScriptRoot
$Errores = [System.Collections.Generic.List[string]]::new()
$CantidadJson = 0
$CantidadPowerShell = 0
$CantidadSkills = 0

function Registrar-Error([string]$Mensaje) {
    [void]$script:Errores.Add($Mensaje)
}

$RutasObligatorias = @(
    'README.md', 'AGENTS.md', 'CLAUDE.md', '.github/copilot-instructions.md',
    '.agents/CONTEXTO_TECNICO.md', '.github/workflows/validar.yml',
    'iniciar.ps1',
    'arranque/instalar.ps1', 'arranque/actualizar.ps1', 'arranque/modulos/yasb.ps1',
    'paquetes/yasb.json',
    'windows/yasb/v2/README.md', 'windows/yasb/v2/temas/README.md',
    'pruebas/validar.ps1'
)

foreach ($Ruta in $RutasObligatorias) {
    if (-not (Test-Path -LiteralPath (Join-Path $Raiz $Ruta) -PathType Leaf)) {
        Registrar-Error "Falta el archivo obligatorio: $Ruta"
    }
}

if (Test-Path -LiteralPath (Join-Path $Raiz 'arranque/preparar-powershell.ps1')) {
    Registrar-Error 'El bootstrap inicial debe estar en la raíz como iniciar.ps1.'
}

foreach ($Archivo in (Get-ChildItem -LiteralPath $Raiz -Recurse -File -Filter '*.json')) {
    try {
        [void](Get-Content -LiteralPath $Archivo.FullName -Raw | ConvertFrom-Json -ErrorAction Stop)
        $CantidadJson++
    }
    catch {
        Registrar-Error "JSON no válido ($($Archivo.FullName)): $($_.Exception.Message)"
    }
}

$ArchivosPowerShell = Get-ChildItem -LiteralPath $Raiz -Recurse -File -Filter '*.ps1'
foreach ($Archivo in $ArchivosPowerShell) {
    $Tokens = $null
    $ErroresSintaxis = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile(
        $Archivo.FullName,
        [ref]$Tokens,
        [ref]$ErroresSintaxis
    )

    if ($ErroresSintaxis.Count -gt 0) {
        foreach ($ErrorSintaxis in $ErroresSintaxis) {
            Registrar-Error "PowerShell no válido ($($Archivo.FullName), línea $($ErrorSintaxis.Extent.StartLineNumber)): $($ErrorSintaxis.Message)"
        }
    }
    else {
        $CantidadPowerShell++
    }
}

$ManifiestoYasb = Get-Content -LiteralPath (Join-Path $Raiz 'paquetes/yasb.json') -Raw | ConvertFrom-Json
if ($ManifiestoYasb.aplicacion.identificadorWinGet -ne 'AmN.yasb') {
    Registrar-Error 'El identificador WinGet de YASB no coincide con el paquete oficial.'
}
if ([int]$ManifiestoYasb.aplicacion.versionMayor -ne 2) {
    Registrar-Error 'El gestor debe limitarse a la rama mayor v2.'
}
if ($ManifiestoYasb.aplicacion.repositorioGitHub -ne 'amnweb/yasb') {
    Registrar-Error 'El repositorio oficial de YASB no coincide con el manifiesto.'
}
if ($ManifiestoYasb.aplicacion.registro.nombre -ne 'YASB Reborn') {
    Registrar-Error 'El nombre de aplicación del Registro no coincide con el MSI oficial de YASB.'
}
if ($ManifiestoYasb.aplicacion.registro.upgradeCode -ne '{3F620CF5-07B5-47FD-8E37-9CA8AD14B608}') {
    Registrar-Error 'El UpgradeCode de YASB no coincide con el manifiesto WinGet.'
}
if ($ManifiestoYasb.aplicacion.configuracion.variableEntorno -ne 'YASB_CONFIG_HOME') {
    Registrar-Error 'La variable de configuración de YASB no coincide con la documentación oficial.'
}

$DirectorioFuenteYasb = Join-Path $Raiz 'windows/yasb/v2'
$RutaConfigBase = Join-Path $DirectorioFuenteYasb 'config.yaml'
$RutaEstilosBase = Join-Path $DirectorioFuenteYasb 'styles.css'
$ExisteConfigBase = Test-Path -LiteralPath $RutaConfigBase -PathType Leaf
$ExistenEstilosBase = Test-Path -LiteralPath $RutaEstilosBase -PathType Leaf

if ($ExisteConfigBase -xor $ExistenEstilosBase) {
    Registrar-Error 'La configuración base de YASB debe incorporar config.yaml y styles.css como pareja.'
}

$DirectorioTemasYasb = Join-Path $DirectorioFuenteYasb 'temas'
if (Test-Path -LiteralPath $DirectorioTemasYasb -PathType Container) {
    foreach ($DirectorioTema in (Get-ChildItem -LiteralPath $DirectorioTemasYasb -Directory -Force)) {
        foreach ($ArchivoTema in @('config.yaml', 'styles.css', 'README.md')) {
            if (-not (Test-Path -LiteralPath (Join-Path $DirectorioTema.FullName $ArchivoTema) -PathType Leaf)) {
                Registrar-Error "El tema YASB '$($DirectorioTema.Name)' no incluye $ArchivoTema."
            }
        }
    }

    $ArchivosEntornoYasb = @(Get-ChildItem -LiteralPath $DirectorioFuenteYasb -Recurse -File -Force -Filter '.env')
    if ($ArchivosEntornoYasb.Count -gt 0) {
        Registrar-Error 'La fuente versionada de YASB no debe contener archivos .env ni secretos locales.'
    }
}

$ContenidoGitIgnore = Get-Content -LiteralPath (Join-Path $Raiz '.gitignore') -Raw
foreach ($ReglaEntorno in @('windows/yasb/v2/.env', 'windows/yasb/v2/**/.env')) {
    if (-not $ContenidoGitIgnore.Contains($ReglaEntorno)) {
        Registrar-Error "Falta la regla de exclusión de secretos YASB en .gitignore: $ReglaEntorno."
    }
}

$ContenidoFuenteYasb = Get-Content -LiteralPath (Join-Path $DirectorioFuenteYasb 'README.md') -Raw
$ContenidoTemasYasb = Get-Content -LiteralPath (Join-Path $DirectorioTemasYasb 'README.md') -Raw
foreach ($RutaEsperada in @('config.yaml', 'styles.css', 'temas/')) {
    if (-not $ContenidoFuenteYasb.Contains($RutaEsperada)) {
        Registrar-Error "La documentación de windows/yasb/v2 no describe $RutaEsperada."
    }
}
foreach ($RutaEsperada in @('config.yaml', 'styles.css', 'README.md', 'assets/')) {
    if (-not $ContenidoTemasYasb.Contains($RutaEsperada)) {
        Registrar-Error "La documentación del catálogo de temas no describe $RutaEsperada."
    }
}

$ContenidoInicio = Get-Content -LiteralPath (Join-Path $Raiz 'iniciar.ps1') -Raw
if (-not $ContenidoInicio.Contains('arranque\instalar.ps1') -or $ContenidoInicio -notmatch 'InstalacionFinal\.Ruta') {
    Registrar-Error 'iniciar.ps1 debe preparar PowerShell 7 y lanzar el asistente.'
}

$ContenidoInstalador = Get-Content -LiteralPath (Join-Path $Raiz 'arranque/instalar.ps1') -Raw
if ($ContenidoInstalador -notmatch 'ValidateSet\(''Total'', ''Parcial''\)') {
    Registrar-Error 'El instalador debe aceptar únicamente los modos Total y Parcial.'
}
if ($ContenidoInstalador -notmatch 'Get-YasbDiagnosis' -or $ContenidoInstalador -notmatch 'Show-YasbDiagnosis') {
    Registrar-Error 'El instalador debe diagnosticar y mostrar el estado de YASB antes de actuar.'
}
if ($ContenidoInstalador -notmatch 'if \(\$Modo -eq ''Parcial''\)' -or $ContenidoInstalador -notmatch 'Confirm-YasbAction') {
    Registrar-Error 'El modo Parcial debe pedir consentimiento solo para acciones pendientes.'
}
if ($ContenidoInstalador -notmatch 'Invoke-YasbAction') {
    Registrar-Error 'El instalador no invoca el módulo de instalación de YASB.'
}

$ContenidoActualizador = Get-Content -LiteralPath (Join-Path $Raiz 'arranque/actualizar.ps1') -Raw
if ($ContenidoActualizador -notmatch 'Get-YasbDiagnosis' -or $ContenidoActualizador -notmatch "Invoke-YasbAction -Action 'Actualizar'") {
    Registrar-Error 'El actualizador debe diagnosticar e invocar únicamente la actualización de YASB.'
}

$ContenidoModuloYasb = Get-Content -LiteralPath (Join-Path $Raiz 'arranque/modulos/yasb.ps1') -Raw
foreach ($TextoObligatorio in @('Get-YasbLatestRelease', 'Get-YasbInstalledInfo', 'Get-YasbConfigInfo', 'Save-YasbConfigBackup', 'prerelease', 'winget', 'Actualizado')) {
    if ($ContenidoModuloYasb -notmatch [regex]::Escape($TextoObligatorio)) {
        Registrar-Error "El módulo YASB no contiene la comprobación esperada: $TextoObligatorio."
    }
}

$RequisitosCicloVida = @(
    'Resolve-YasbCliPath',
    'Wait-YasbProcessesStopped',
    'Stop-YasbProcess',
    'Start-YasbProcess',
    'yasbc.exe',
    '& $CliPath stop --silent',
    '& $CliPath stop --force --silent',
    '& $CliPath start --silent'
)
foreach ($Requisito in $RequisitosCicloVida) {
    if (-not $ContenidoModuloYasb.Contains($Requisito)) {
        Registrar-Error "El módulo YASB no implementa correctamente el ciclo de vida del proceso: $Requisito."
    }
}

$PosicionDetencion = $ContenidoModuloYasb.LastIndexOf('Stop-YasbProcess -CliPath')
$PosicionBackup = $ContenidoModuloYasb.LastIndexOf('$Backup = Save-YasbConfigBackup')
$PosicionWinGet = $ContenidoModuloYasb.LastIndexOf('& $Winget.Source @Arguments')
if ($PosicionDetencion -lt 0 -or $PosicionBackup -lt 0 -or $PosicionWinGet -lt 0 -or
    -not ($PosicionDetencion -lt $PosicionBackup -and $PosicionBackup -lt $PosicionWinGet)) {
    Registrar-Error 'La actualización debe detener YASB antes del backup y de ejecutar WinGet.'
}
if ($ContenidoModuloYasb -match '(?i)\bStop-Process\b|\btaskkill(?:\.exe)?\b') {
    Registrar-Error 'El módulo YASB no debe finalizar el proceso directamente; debe utilizar yasbc.exe.'
}
if ($ContenidoModuloYasb -notmatch 'finally\s*\{[\s\S]*?Start-YasbProcess -CliPath') {
    Registrar-Error 'La actualización debe intentar restaurar YASB si estaba activo antes de operar.'
}

$PatronComponentesInactivos = '(?i)Windows Terminal|Komorebi|WHKD|Oh My Posh|OhMyPosh|paquetes\\aplicaciones\.json|paquetes\\modulos-powershell\.json'
foreach ($ArchivoActivo in @(
    (Join-Path $Raiz 'arranque/instalar.ps1'),
    (Join-Path $Raiz 'arranque/actualizar.ps1'),
    (Join-Path $Raiz 'arranque/modulos/yasb.ps1')
)) {
    $ContenidoActivo = Get-Content -LiteralPath $ArchivoActivo -Raw
    if ($ContenidoActivo -match $PatronComponentesInactivos) {
        Registrar-Error "El flujo activo todavía hace referencia a un componente aplazado: $ArchivoActivo"
    }
}

$DirectorioWindows = Join-Path $Raiz 'windows'
if (Test-Path -LiteralPath $DirectorioWindows -PathType Container) {
    $ArchivosCompartidos = Get-ChildItem -LiteralPath $DirectorioWindows -Recurse -File |
        Where-Object { $_.Name -ne 'perfil.local.ejemplo.ps1' }

    $PatronLocal = '(?i)([A-Z]:\\\\Users\\\\[^\\\\\\s]+|[A-Z]:\\\\dev(?:\\\\|$)|\\b\\d{1,3}(?:\\.\\d{1,3}){3}\\b|\\bssh\\s+\\w+@)'
    foreach ($Archivo in $ArchivosCompartidos) {
        $Contenido = Get-Content -LiteralPath $Archivo.FullName -Raw
        if ($Contenido -match $PatronLocal) {
            Registrar-Error "Hay una ruta o dato de equipo en una configuración compartida: $($Archivo.FullName)"
        }
    }
}

$Skills = @(
    'dotfiles-arquitectura', 'dotfiles-powershell', 'dotfiles-terminal', 'dotfiles-komorebi',
    'dotfiles-paquetes', 'dotfiles-instalacion', 'dotfiles-seguridad', 'dotfiles-pruebas',
    'dotfiles-yasb'
)

foreach ($Skill in $Skills) {
    $RutaOrigen = Join-Path $Raiz ".agents/skills/$Skill/SKILL.md"
    $RutaEspejo = Join-Path $Raiz ".claude/skills/$Skill/SKILL.md"

    if (-not (Test-Path -LiteralPath $RutaOrigen -PathType Leaf)) {
        Registrar-Error "Falta la skill principal: $RutaOrigen"
        continue
    }
    if (-not (Test-Path -LiteralPath $RutaEspejo -PathType Leaf)) {
        Registrar-Error "Falta la copia de Claude: $RutaEspejo"
        continue
    }

    $HashOrigen = (Get-FileHash -LiteralPath $RutaOrigen -Algorithm SHA256).Hash
    $HashEspejo = (Get-FileHash -LiteralPath $RutaEspejo -Algorithm SHA256).Hash
    if ($HashOrigen -ne $HashEspejo) {
        Registrar-Error "Las copias de la skill no coinciden: $Skill"
        continue
    }

    $ContenidoSkill = Get-Content -LiteralPath $RutaOrigen -Raw
    if (-not $ContenidoSkill.Contains("name: $Skill")) {
        Registrar-Error "El nombre declarado no coincide con la carpeta de la skill: $Skill"
        continue
    }
    if ($ContenidoSkill -notmatch '(?m)^description:\s*\S') {
        Registrar-Error "La skill no declara una descripción: $Skill"
        continue
    }

    $CantidadSkills++
}

$TextoReadme = Get-Content -LiteralPath (Join-Path $Raiz 'README.md') -Raw
$ReferenciasLocales = [regex]::Matches($TextoReadme, '(?:href|src)="(\./[^"]+)"|\]\((\./[^)#]+)\)')
foreach ($Referencia in $ReferenciasLocales) {
    if ($Referencia.Groups[1].Success) {
        $RutaRelativa = $Referencia.Groups[1].Value
    }
    else {
        $RutaRelativa = $Referencia.Groups[2].Value
    }

    $RutaSistema = $RutaRelativa.Replace('/', '\')
    if (-not (Test-Path -LiteralPath (Join-Path $Raiz $RutaSistema))) {
        Registrar-Error "Enlace local roto en README: $RutaRelativa"
    }
}

if ($Errores.Count -gt 0) {
    foreach ($ErrorValidacion in $Errores) {
        Write-Host "[ERROR] $ErrorValidacion" -ForegroundColor Red
    }
    exit 1
}

Write-Host "[OK] JSON válidos: $CantidadJson" -ForegroundColor Green
Write-Host "[OK] Scripts PowerShell sin errores de sintaxis: $CantidadPowerShell" -ForegroundColor Green
Write-Host '[OK] Bootstrap obligatorio de PowerShell 7' -ForegroundColor Green
Write-Host '[OK] Diagnóstico Total/Parcial para YASB v2' -ForegroundColor Green
Write-Host '[OK] Detección, actualización y conservación de configuración YASB' -ForegroundColor Green
Write-Host '[OK] Estructura fuente y catálogo de temas YASB v2' -ForegroundColor Green
Write-Host '[OK] Componentes antiguos excluidos del flujo activo' -ForegroundColor Green
Write-Host '[OK] Configuraciones compartidas sin rutas locales detectadas' -ForegroundColor Green
Write-Host '[OK] Enlaces locales del README' -ForegroundColor Green
Write-Host "[OK] Skills completas y sincronizadas: $CantidadSkills" -ForegroundColor Green

#requires -Version 7.0

function Get-YasbManifest {
    param([Parameter(Mandatory)][string]$Root)

    $Path = Join-Path $Root 'paquetes\yasb.json'
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        throw "No se encontró el manifiesto de YASB: $Path"
    }

    Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json
}

function Get-YasbLatestRelease {
    param(
        [Parameter(Mandatory)][string]$Repository,
        [Parameter(Mandatory)][int]$MajorVersion
    )

    $Uri = "https://api.github.com/repos/$Repository/releases?per_page=100"
    $Headers = @{
        Accept       = 'application/vnd.github+json'
        'User-Agent' = 'ninpl-dotfiles'
    }

    try {
        $Releases = Invoke-RestMethod -Uri $Uri -Method Get -Headers $Headers -TimeoutSec 30
    }
    catch {
        throw "No se pudo consultar GitHub: $($_.Exception.Message)"
    }

    $Candidates = foreach ($Release in @($Releases)) {
        if ($Release.draft -or $Release.prerelease) { continue }

        $Tag = [string]$Release.tag_name
        if ($Tag -match "^[vV]?(?<version>$MajorVersion\.\d+\.\d+)$") {
            $VersionText = $Matches['version']
        }
        else {
            continue
        }

        try {
            [PSCustomObject]@{
                Version    = [version]$VersionText
                Tag        = $Tag
                Published  = [string]$Release.published_at
            }
        }
        catch {
            continue
        }
    }

    $Latest = $Candidates | Sort-Object -Property Version -Descending | Select-Object -First 1
    if (-not $Latest) {
        throw "GitHub no publicó una versión estable válida de YASB $MajorVersion.x."
    }

    $Latest
}

function Get-YasbInstalledInfo {
    param([Parameter(Mandatory)]$Manifest)

    $DisplayName = [string]$Manifest.aplicacion.registro.nombre
    $RegistryPaths = @(
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )

    $Entries = [System.Collections.Generic.List[object]]::new()

    foreach ($RegistryPath in $RegistryPaths) {
        foreach ($Entry in @(Get-ItemProperty -Path $RegistryPath -ErrorAction SilentlyContinue)) {
            if ([string]$Entry.DisplayName -notmatch ('(?i)^' + [regex]::Escape($DisplayName) + '$')) {
                continue
            }

            $VersionText = [string]$Entry.DisplayVersion
            $VersionMatch = [regex]::Match($VersionText, '\d+(?:\.\d+){1,3}')
            $Version = $null

            if ($VersionMatch.Success) {
                try { $Version = [version]$VersionMatch.Value } catch {}
            }

            $Entries.Add([PSCustomObject]@{
                Nombre        = [string]$Entry.DisplayName
                VersionTexto  = $VersionText
                Version       = $Version
                Ubicacion     = [string]$Entry.InstallLocation
                ProductCode   = [string]$Entry.PSChildName
                ClaveRegistro = [string]$Entry.PSPath
            })
        }
    }

    $UniqueEntries = @(
        $Entries |
            Group-Object -Property {
                if ($_.ProductCode) { $_.ProductCode } else { $_.ClaveRegistro }
            } |
            ForEach-Object { $_.Group[0] }
    )

    $Command = Get-Command -Name 'yasb.exe', 'yasb' -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    $Process = Get-Process -Name 'yasb' -ErrorAction SilentlyContinue | Select-Object -First 1

    [PSCustomObject]@{
        Entradas         = $UniqueEntries
        ComandoDetectado = $Command
        ProcesoDetectado = $Process
    }
}

function Get-YasbConfigInfo {
    param([Parameter(Mandatory)]$Manifest)

    $Variable = [string]$Manifest.aplicacion.configuracion.variableEntorno
    $CustomPath = $null

    foreach ($Scope in @('Process', 'User', 'Machine')) {
        $Value = [Environment]::GetEnvironmentVariable($Variable, $Scope)
        if (-not [string]::IsNullOrWhiteSpace($Value)) {
            $CustomPath = [Environment]::ExpandEnvironmentVariables($Value)
            break
        }
    }

    if ($CustomPath) {
        $Directory = [System.IO.Path]::GetFullPath($CustomPath)
        $Source = 'Variable de entorno'
    }
    else {
        $Directory = Join-Path $HOME $Manifest.aplicacion.configuracion.directorioPredeterminado
        $Source = 'Ruta predeterminada'
    }

    $ConfigFile = Join-Path $Directory 'config.yaml'
    $StyleFile = Join-Path $Directory 'styles.css'
    $HasConfig = Test-Path -LiteralPath $ConfigFile -PathType Leaf
    $HasStyles = Test-Path -LiteralPath $StyleFile -PathType Leaf

    $State = if ($HasConfig -and $HasStyles) {
        'Configuración existente'
    }
    elseif ($HasConfig -or $HasStyles) {
        'Configuración incompleta'
    }
    elseif (Test-Path -LiteralPath $Directory -PathType Container) {
        'Carpeta vacía'
    }
    else {
        'Sin configurar'
    }

    [PSCustomObject]@{
        Directorio = $Directory
        Origen     = $Source
        Estado     = $State
        ConfigYaml = $HasConfig
        StylesCss  = $HasStyles
    }
}

function Get-YasbDiagnosis {
    param([Parameter(Mandatory)][string]$Root)

    $Manifest = Get-YasbManifest -Root $Root
    $MajorVersion = [int]$Manifest.aplicacion.versionMayor
    $InstalledInfo = Get-YasbInstalledInfo -Manifest $Manifest
    $ConfigInfo = Get-YasbConfigInfo -Manifest $Manifest

    $Latest = $null
    $ReleaseError = $null

    try {
        $Latest = Get-YasbLatestRelease -Repository $Manifest.aplicacion.repositorioGitHub -MajorVersion $MajorVersion
    }
    catch {
        $ReleaseError = $_.Exception.Message
    }

    $Winget = Get-Command winget -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1

    $Installed = @($InstalledInfo.Entradas)
    $State = $null
    $Action = $null
    $InstalledVersion = $null
    $Blocker = $null

    if ($Installed.Count -gt 1) {
        $State = 'Varias instalaciones detectadas'
        $Blocker = 'Se encontraron varias entradas de instalación. No se modificará ninguna.'
    }
    elseif ($Installed.Count -eq 1) {
        $Current = $Installed[0]
        $InstalledVersion = $Current.Version

        if (-not $Current.Version) {
            $State = 'Versión no identificada'
            $Blocker = "Windows registra YASB, pero su versión no se pudo interpretar: $($Current.VersionTexto)."
        }
        elseif ($Current.Version.Major -ne $MajorVersion) {
            $State = 'Versión principal diferente'
            $Blocker = "Se detectó YASB $($Current.VersionTexto). Este módulo solo administra YASB v$MajorVersion y no realizará cambios entre versiones principales."
        }
        elseif ($ReleaseError) {
            $State = 'No se pudo consultar la versión estable'
            $Blocker = $ReleaseError
        }
        elseif ($Current.Version -lt $Latest.Version) {
            $State = 'Actualización disponible'
            $Action = 'Actualizar'
        }
        elseif ($Current.Version -eq $Latest.Version) {
            $State = 'Actualizado'
        }
        else {
            $State = 'Versión superior a la release consultada'
            $Blocker = 'La instalación es más reciente que la última release estable encontrada. No se realizará un downgrade.'
        }
    }
    elseif ($InstalledInfo.ProcesoDetectado -or $InstalledInfo.ComandoDetectado) {
        $State = 'Instalación no registrada'
        $Blocker = 'Se detectó un proceso o ejecutable de YASB, pero no una instalación MSI reconocida. No se instalará otra copia.'
    }
    elseif ($ReleaseError) {
        $State = 'No se pudo consultar la versión estable'
        $Blocker = $ReleaseError
    }
    else {
        $State = 'No instalado'
        $Action = 'Instalar'
    }

    if ($Action -and -not $Winget) {
        $Blocker = 'WinGet no está disponible. Instala App Installer desde Microsoft Store.'
        $State = 'WinGet no disponible'
        $Action = $null
    }

    [PSCustomObject]@{
        Nombre            = [string]$Manifest.aplicacion.nombre
        Identificador     = [string]$Manifest.aplicacion.identificadorWinGet
        VersionMayor      = $MajorVersion
        Estado            = $State
        Accion            = $Action
        VersionInstalada  = $InstalledVersion
        VersionObjetivo   = if ($Latest) { $Latest.Version } else { $null }
        ReleaseTag        = if ($Latest) { $Latest.Tag } else { $null }
        Configuracion     = $ConfigInfo
        Bloqueo           = $Blocker
        Manifest          = $Manifest
    }
}

function Show-YasbDiagnosis {
    param([Parameter(Mandatory)]$Diagnosis)

    Write-Host ''
    Write-Host '  DIAGNÓSTICO DEL EQUIPO' -ForegroundColor Cyan
    Write-Host '  ─────────────────────────────────────────' -ForegroundColor DarkCyan

    Write-Host '  YASB v2              ' -NoNewline -ForegroundColor White
    switch ($Diagnosis.Estado) {
        'Actualizado' { Write-Host '✓ Actualizado' -ForegroundColor Green }
        'Actualización disponible' { Write-Host '! Actualización disponible' -ForegroundColor Yellow }
        'No instalado' { Write-Host '! No instalado' -ForegroundColor Yellow }
        default { Write-Host "! $($Diagnosis.Estado)" -ForegroundColor Yellow }
    }

    if ($Diagnosis.VersionInstalada) {
        Write-Host "  Versión instalada    $($Diagnosis.VersionInstalada)" -ForegroundColor Gray
    }
    if ($Diagnosis.VersionObjetivo) {
        Write-Host "  Última versión v2    $($Diagnosis.VersionObjetivo)" -ForegroundColor Gray
    }

    Write-Host "  Configuración        $($Diagnosis.Configuracion.Estado)" -ForegroundColor Gray
    Write-Host "  Directorio           $($Diagnosis.Configuracion.Directorio)" -ForegroundColor DarkGray

    if ($Diagnosis.Bloqueo) {
        Write-Host "  Aviso                $($Diagnosis.Bloqueo)" -ForegroundColor Yellow
    }

    Write-Host '  ─────────────────────────────────────────' -ForegroundColor DarkCyan
}

function Save-YasbConfigBackup {
    param([Parameter(Mandatory)]$ConfigInfo)

    if (-not (Test-Path -LiteralPath $ConfigInfo.Directorio -PathType Container)) {
        return $null
    }

    $Items = @(Get-ChildItem -LiteralPath $ConfigInfo.Directorio -Force -ErrorAction Stop)
    if ($Items.Count -eq 0) { return $null }

    $BackupRoot = Join-Path $HOME '.config\dotfiles\copias\yasb'
    $BackupPath = Join-Path $BackupRoot (Get-Date -Format 'yyyyMMdd-HHmmss-fff')
    New-Item -ItemType Directory -Path $BackupPath -Force | Out-Null

    foreach ($Item in $Items) {
        Copy-Item -LiteralPath $Item.FullName -Destination $BackupPath -Recurse -Force -ErrorAction Stop
    }

    $BackupPath
}

function Invoke-YasbAction {
    param(
        [Parameter(Mandatory)][ValidateSet('Instalar', 'Actualizar')][string]$Action,
        [Parameter(Mandatory)]$Diagnosis
    )

    if (-not $Diagnosis.VersionObjetivo) {
        throw 'No hay una versión estable v2 verificada para continuar.'
    }

    $Winget = Get-Command winget -CommandType Application -ErrorAction Stop |
        Select-Object -First 1
    $Version = $Diagnosis.VersionObjetivo.ToString()
    $PackageId = $Diagnosis.Identificador

    Write-Host ''
    Write-Host "  Comprobando YASB $Version en WinGet..." -ForegroundColor Cyan
    & $Winget.Source show --id $PackageId --exact --version $Version --source winget --accept-source-agreements --disable-interactivity *> $null
    if ($LASTEXITCODE -ne 0) {
        throw "WinGet no ofrece YASB $Version. No se ha modificado el equipo."
    }

    if ($Action -eq 'Actualizar') {
        $Backup = Save-YasbConfigBackup -ConfigInfo $Diagnosis.Configuracion
        if ($Backup) {
            Write-Host "  ✓ Copia de seguridad: $Backup" -ForegroundColor Green
        }
        else {
            Write-Host '  › No hay archivos de configuración que respaldar.' -ForegroundColor DarkGray
        }
    }

    $Operation = if ($Action -eq 'Instalar') { 'install' } else { 'upgrade' }
    $Arguments = @(
        $Operation,
        '--id', $PackageId,
        '--exact',
        '--version', $Version,
        '--source', 'winget',
        '--silent',
        '--accept-package-agreements',
        '--accept-source-agreements',
        '--disable-interactivity'
    )

    Write-Host "  › $Action YASB v$($Diagnosis.VersionMayor) $Version..." -ForegroundColor Cyan
    & $Winget.Source @Arguments
    $ExitCode = $LASTEXITCODE

    if ($ExitCode -ne 0) {
        throw "WinGet no pudo $Action YASB. Código: $ExitCode."
    }

    $Final = Get-YasbInstalledInfo -Manifest $Diagnosis.Manifest
    $FinalEntries = @($Final.Entradas)

    if ($FinalEntries.Count -ne 1 -or -not $FinalEntries[0].Version -or $FinalEntries[0].Version -ne $Diagnosis.VersionObjetivo) {
        throw "WinGet terminó, pero no se pudo verificar YASB $Version en el Registro de Windows."
    }

    Write-Host "  ✓ YASB $Version instalado y verificado." -ForegroundColor Green
}

function Confirm-YasbAction {
    param(
        [Parameter(Mandatory)][string]$Action,
        [Parameter(Mandatory)]$Diagnosis
    )

    if ($Action -eq 'Instalar') {
        $Question = "No se ha detectado YASB. ¿Quieres instalar YASB v$($Diagnosis.VersionObjetivo)?"
    }
    else {
        $Question = "Hay una actualización de YASB $($Diagnosis.VersionInstalada) a $($Diagnosis.VersionObjetivo). ¿Quieres actualizar?"
    }

    while ($true) {
        Write-Host '  ? ' -ForegroundColor Cyan -NoNewline
        $Answer = (Read-Host "$Question [S/N]").Trim().ToLowerInvariant()

        if ($Answer -in @('s', 'si', 'sí', 'y', 'yes')) { return $true }
        if ($Answer -in @('n', 'no')) { return $false }

        Write-Host '  ! Responde S o N.' -ForegroundColor Yellow
    }
}

function Show-YasbFirstRunInfo {
    param([Parameter(Mandatory)]$Diagnosis)

    if ($Diagnosis.Configuracion.Estado -eq 'Sin configurar' -or $Diagnosis.Configuracion.Estado -eq 'Carpeta vacía') {
        Write-Host '  › Todavía no hay configuración de YASB. El asistente inicial de YASB la creará al abrir la aplicación por primera vez.' -ForegroundColor DarkGray
    }
    elseif ($Diagnosis.Configuracion.Estado -eq 'Configuración incompleta') {
        Write-Host '  ! La configuración existente parece incompleta. Se ha conservado sin modificar.' -ForegroundColor Yellow
    }
    else {
        Write-Host '  ✓ La configuración existente se conserva.' -ForegroundColor Green
    }
}

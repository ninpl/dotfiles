#requires -Version 7.0

function Escribir-EstadoYasb {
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

function Obtener-ManifiestoYasb {
    param([Parameter(Mandatory)][string]$Raiz)

    $Ruta = Join-Path $Raiz 'paquetes\yasb.json'
    if (-not (Test-Path -LiteralPath $Ruta -PathType Leaf)) {
        throw "No existe el manifiesto de YASB: $Ruta"
    }

    Get-Content -LiteralPath $Ruta -Raw | ConvertFrom-Json
}

function Obtener-UltimaVersionYasb {
    param([Parameter(Mandatory)][string]$Repositorio)

    $Uri = "https://api.github.com/repos/$Repositorio/releases?per_page=100"
    $Cabeceras = @{
        Accept      = 'application/vnd.github+json'
        'User-Agent' = 'ninpl-dotfiles'
    }

    try {
        $Versiones = Invoke-RestMethod -Uri $Uri -Method Get -Headers $Cabeceras -TimeoutSec 30
    }
    catch {
        throw "No se pudieron consultar las versiones estables de YASB en GitHub: $($_.Exception.Message)"
    }

    $Candidatas = foreach ($Release in @($Versiones)) {
        if ($Release.draft -or $Release.prerelease) { continue }
        if ($Release.tag_name -notmatch '^v?(?<version>2\.\d+\.\d+)$') { continue }

        try {
            [PSCustomObject]@{
                Version = [version]$Matches.version
                Etiqueta = [string]$Release.tag_name
            }
        }
        catch {
            continue
        }
    }

    $Ultima = $Candidatas | Sort-Object -Property Version -Descending | Select-Object -First 1
    if (-not $Ultima) {
        throw 'GitHub no publicó una versión estable válida para YASB 2.x.'
    }

    $Ultima
}

function Obtener-InstalacionesYasb {
    $RutasRegistro = @(
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )

    $Encontradas = [System.Collections.Generic.List[object]]::new()

    foreach ($RutaRegistro in $RutasRegistro) {
        $Entradas = Get-ItemProperty -Path $RutaRegistro -ErrorAction SilentlyContinue
        foreach ($Entrada in $Entradas) {
            $Nombre = [string]$Entrada.DisplayName
            if ($Nombre -notmatch '(?i)^(YASB|Yet Another Status Bar)(?:\s|$)') { continue }

            $VersionTexto = [string]$Entrada.DisplayVersion
            $Coincidencia = [regex]::Match($VersionTexto, '\d+\.\d+\.\d+')
            $Version = $null
            if ($Coincidencia.Success) {
                try { $Version = [version]$Coincidencia.Value } catch {}
            }

            $Encontradas.Add([PSCustomObject]@{
                Nombre        = $Nombre
                VersionTexto  = $VersionTexto
                Version       = $Version
                Ubicacion     = [string]$Entrada.InstallLocation
                ClaveRegistro = [string]$Entrada.PSPath
            })
        }
    }

    $Grupos = @($Encontradas | Group-Object -Property { "$($_.VersionTexto)|$($_.Ubicacion)" })
    @($Grupos | ForEach-Object { $_.Group[0] })
}

function Obtener-DirectorioConfiguracionYasb {
    param([Parameter(Mandatory)]$Manifiesto)

    $Variable = [string]$Manifiesto.aplicacion.variableDirectorioConfiguracion
    $Directorio = [Environment]::GetEnvironmentVariable($Variable, 'Process')

    if ([string]::IsNullOrWhiteSpace($Directorio)) {
        $Directorio = [Environment]::GetEnvironmentVariable($Variable, 'User')
    }

    if ([string]::IsNullOrWhiteSpace($Directorio)) {
        $Directorio = Join-Path $HOME $Manifiesto.aplicacion.directorioConfiguracion
    }

    [Environment]::ExpandEnvironmentVariables($Directorio)
}

function Respaldar-ConfiguracionYasb {
    param([Parameter(Mandatory)][string]$Directorio)

    if (-not (Test-Path -LiteralPath $Directorio -PathType Container)) { return $null }

    $Elementos = @(Get-ChildItem -LiteralPath $Directorio -Force -ErrorAction Stop)
    if ($Elementos.Count -eq 0) { return $null }

    $RaizCopias = Join-Path $HOME '.config\dotfiles\copias\yasb'
    $Destino = Join-Path $RaizCopias (Get-Date -Format 'yyyyMMdd-HHmmss-fff')
    New-Item -ItemType Directory -Path $Destino -Force | Out-Null

    foreach ($Elemento in $Elementos) {
        Copy-Item -LiteralPath $Elemento.FullName -Destination $Destino -Recurse -Force -ErrorAction Stop
    }

    $Destino
}

function Comprobar-VersionWinGetYasb {
    param(
        [Parameter(Mandatory)][string]$Winget,
        [Parameter(Mandatory)][string]$Identificador,
        [Parameter(Mandatory)][string]$Version
    )

    & $Winget show --id $Identificador --exact --version $Version --source winget --accept-source-agreements --disable-interactivity *> $null
    if ($LASTEXITCODE -ne 0) {
        throw "WinGet todavía no ofrece YASB $Version. Actualiza los orígenes con 'winget source update' y vuelve a intentarlo."
    }
}

function Invocar-WinGetYasb {
    param(
        [Parameter(Mandatory)][ValidateSet('install', 'upgrade')][string]$Operacion,
        [Parameter(Mandatory)][string]$Winget,
        [Parameter(Mandatory)][string]$Identificador,
        [Parameter(Mandatory)][string]$Version
    )

    $Argumentos = @(
        $Operacion,
        '--id', $Identificador,
        '--exact',
        '--version', $Version,
        '--source', 'winget',
        '--silent',
        '--accept-package-agreements',
        '--accept-source-agreements',
        '--disable-interactivity'
    )

    Write-Host ''
    Escribir-EstadoYasb -Tipo info -Mensaje "WinGet va a $Operacion YASB $Version."
    Write-Host ''

    & $Winget @Argumentos
    $Codigo = $LASTEXITCODE

    if ($Codigo -ne 0) {
        throw "WinGet no pudo $Operacion YASB $Version. Código: $Codigo."
    }
}

function Gestionar-YasbV2 {
    param(
        [Parameter(Mandatory)][string]$Raiz,
        [switch]$InstalarSiFalta
    )

    if ($env:OS -ne 'Windows_NT') { throw 'YASB solo está disponible para Windows.' }

    $Manifiesto = Obtener-ManifiestoYasb -Raiz $Raiz
    $Identificador = [string]$Manifiesto.aplicacion.identificadorWinGet
    $VersionMayor = [int]$Manifiesto.aplicacion.versionMayor
    $Repositorio = [string]$Manifiesto.aplicacion.repositorioGitHub
    $DirectorioConfiguracion = Obtener-DirectorioConfiguracionYasb -Manifiesto $Manifiesto
    $Instalaciones = @(Obtener-InstalacionesYasb)

    if ($Instalaciones.Count -gt 1) {
        foreach ($Instalacion in $Instalaciones) {
            Escribir-EstadoYasb -Tipo aviso -Mensaje "Instalación detectada: $($Instalacion.Nombre) $($Instalacion.VersionTexto) — $($Instalacion.Ubicacion)"
        }
        throw 'Se detectaron varias instalaciones de YASB. No se modificará ninguna hasta resolver la duplicidad.'
    }

    if ($Instalaciones.Count -eq 0 -and -not $InstalarSiFalta) {
        Escribir-EstadoYasb -Tipo aviso -Mensaje 'YASB no está instalado. Se omite la actualización.'
        return
    }

    if ($Instalaciones.Count -eq 1) {
        $Instalacion = $Instalaciones[0]

        if (-not $Instalacion.Version) {
            throw "YASB está instalado, pero no se pudo interpretar su versión ('$($Instalacion.VersionTexto)'). No se intentará instalar otra copia."
        }

        if ($Instalacion.Version.Major -ne $VersionMayor) {
            throw "Se detectó YASB $($Instalacion.VersionTexto). Este módulo administra exclusivamente YASB v$VersionMayor y no degradará ni reemplazará otra versión principal."
        }
    }

    Escribir-EstadoYasb -Tipo info -Mensaje "Consultando la última versión estable de YASB v$VersionMayor..."
    $UltimaVersion = Obtener-UltimaVersionYasb -Repositorio $Repositorio
    $VersionObjetivo = $UltimaVersion.Version.ToString()

    if ($Instalaciones.Count -eq 1) {
        Escribir-EstadoYasb -Tipo ok -Mensaje "YASB v2 detectado: $($Instalacion.VersionTexto)"

        if ($Instalacion.Version -eq $UltimaVersion.Version) {
            Escribir-EstadoYasb -Tipo ok -Mensaje "YASB ya está actualizado a la versión $VersionObjetivo."
            Escribir-EstadoYasb -Tipo info -Mensaje "Configuración conservada: $DirectorioConfiguracion"
            return
        }

        if ($Instalacion.Version -gt $UltimaVersion.Version) {
            Escribir-EstadoYasb -Tipo aviso -Mensaje "La instalación ($($Instalacion.VersionTexto)) es más reciente que la última versión estable v2 publicada ($VersionObjetivo). No se realizará un downgrade."
            return
        }

        $Operacion = 'upgrade'
        Escribir-EstadoYasb -Tipo info -Mensaje "Actualización disponible: $($Instalacion.VersionTexto) → $VersionObjetivo."
    }
    else {
        $Operacion = 'install'
        Escribir-EstadoYasb -Tipo info -Mensaje "YASB no está instalado. Se instalará la versión estable $VersionObjetivo."

        if (Test-Path -LiteralPath $DirectorioConfiguracion -PathType Container) {
            Escribir-EstadoYasb -Tipo ok -Mensaje "Se conservará la configuración existente: $DirectorioConfiguracion"
        }
    }

    $WingetComando = Get-Command winget -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if (-not $WingetComando) { throw 'WinGet no está disponible. Instala App Installer desde Microsoft Store.' }

    Comprobar-VersionWinGetYasb -Winget $WingetComando.Source -Identificador $Identificador -Version $VersionObjetivo

    if ($Operacion -eq 'upgrade') {
        $Copia = Respaldar-ConfiguracionYasb -Directorio $DirectorioConfiguracion
        if ($Copia) {
            Escribir-EstadoYasb -Tipo ok -Mensaje "Copia de seguridad de YASB creada: $Copia"
        }
        else {
            Escribir-EstadoYasb -Tipo info -Mensaje 'No hay archivos de configuración que respaldar.'
        }
    }

    Invocar-WinGetYasb -Operacion $Operacion -Winget $WingetComando.Source -Identificador $Identificador -Version $VersionObjetivo

    $InstalacionFinal = @(Obtener-InstalacionesYasb)
    if ($InstalacionFinal.Count -eq 1 -and $InstalacionFinal[0].Version -eq $UltimaVersion.Version) {
        Escribir-EstadoYasb -Tipo ok -Mensaje "YASB $VersionObjetivo instalado y verificado."
    }
    elseif ($InstalacionFinal.Count -eq 0) {
        Escribir-EstadoYasb -Tipo aviso -Mensaje 'WinGet terminó correctamente, pero no se encontró la entrada de instalación en el registro para verificar la versión.'
    }
    else {
        throw "La verificación posterior no coincide con la versión solicitada ($VersionObjetivo)."
    }

    if (Test-Path -LiteralPath $DirectorioConfiguracion -PathType Container) {
        Escribir-EstadoYasb -Tipo info -Mensaje "Configuración conservada en: $DirectorioConfiguracion"
    }
    else {
        Escribir-EstadoYasb -Tipo info -Mensaje 'YASB creará su configuración inicial al abrirse por primera vez.'
    }
}

function Instalar-YasbV2 {
    param([Parameter(Mandatory)][string]$Raiz)

    Gestionar-YasbV2 -Raiz $Raiz -InstalarSiFalta
}

function Actualizar-YasbV2 {
    param([Parameter(Mandatory)][string]$Raiz)

    Gestionar-YasbV2 -Raiz $Raiz
}

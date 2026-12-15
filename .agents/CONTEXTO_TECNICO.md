# Contexto técnico de dotfiles

## Identidad y estado

- Repositorio: `ninpl/dotfiles`.
- Rama principal: `main`.
- Propósito: mantener configuraciones personales reproducibles y scripts de instalación selectiva para el entorno de trabajo.
- Idioma de mantenimiento: español.
- Plataforma con implementación versionada: Windows.
- Linux aparece como referencia histórica en README, pero no dispone todavía de configuraciones ni procedimientos de instalación en el árbol actual.
- No hay despliegue web ni publicación de artefactos en dominios externos.

Este documento describe lo que existe en el repositorio. No convierte las ideas futuras en funciones implementadas.

## Estructura real

- `AGENTS.md`: instrucciones generales para agentes.
- `CLAUDE.md`: punto de entrada para Claude; remite a las instrucciones comunes.
- `.agents/CONTEXTO_TECNICO.md`: este documento.
- `.agents/skills/`: skills de referencia para agentes.
- `.claude/skills/`: copias de las skills para Claude; deben ser idénticas a `.agents/skills/`.
- `.github/workflows/validar.yml`: validación automática en Windows.
- `iniciar.ps1`: punto de entrada del repositorio; prepara PowerShell 7 mediante WinGet.
- `arranque/instalar.ps1`: asistente interactivo Total/Parcial y motor de instalación selectiva.
- `arranque/modulos/yasb.ps1`: detección, instalación y actualización específicas de YASB v2.
- `arranque/actualizar.ps1`: actualización limitada a aplicaciones y módulos declarados.
- `arranque/iniciar-komorebi.ps1`: inicio manual de Komorebi.
- `paquetes/aplicaciones.json`: identificadores WinGet de aplicaciones generales.
- `paquetes/yasb.json`: identificador WinGet, repositorio, rama mayor y ubicación de configuración de YASB.
- `paquetes/modulos-powershell.json`: módulos PowerShell de PSGallery.
- `paquetes/fuentes.json`: tipografías e instrucciones de instalación manual.
- `pruebas/validar.ps1`: comprobaciones estáticas y de integridad del repositorio.
- `windows/powershell/`: perfil compartido y plantilla de personalización local.
- `windows/terminal/settings.json`: configuración de Windows Terminal.
- `windows/oh-my-posh/n9p.omp.json`: tema personalizado de Oh My Posh.
- `windows/komorebi/komorebi.ps1`: configuración principal de Komorebi.
- `windows/komorebi/komorebi.generado.ps1`: reglas generadas por Komorebi.
- `windows/whkd/whkdrc`: atajos y comandos de WHKD.
- `res/`: imágenes y recursos usados por README.

## Componentes y dependencias

### Aplicaciones WinGet

`paquetes/aplicaciones.json` declara:

| Nombre | Identificador |
| --- | --- |
| PowerShell 7 | `Microsoft.PowerShell` |
| Windows Terminal | `Microsoft.WindowsTerminal` |
| Oh My Posh | `JanDeDobbeleer.OhMyPosh` |
| Komorebi | `LGUG2Z.komorebi` |
| WHKD | `LGUG2Z.whkd` |

El manifiesto no fija versiones. El instalador utiliza `winget list` para detectar aplicaciones existentes y `winget install` para las que faltan. No se debe interpretar el manifiesto como una lista de todos los programas del usuario.

### Módulos PowerShell

`paquetes/modulos-powershell.json` declara `Terminal-Icons` y `posh-git`, instalados desde `PSGallery` con ámbito `CurrentUser`.

### Fuentes

`paquetes/fuentes.json` declara `FiraCode Nerd Font`, con licencia OFL-1.1 y origen Nerd Fonts. La instalación es manual; el repositorio no descarga ni instala fuentes automáticamente.

## Instalador y actualizador

### Punto de entrada

`iniciar.ps1` es el primer paso del sistema. Está diseñado para ejecutarse desde Windows PowerShell 5.1, comprueba WinGet y detecta PowerShell 7. Si falta, instala la versión estable disponible; si existe, consulta si WinGet ofrece una actualización. El código de WinGet `-1978335212` se interpreta como ausencia de actualizaciones aplicables, no como fallo fatal. Cuando PowerShell 7 queda disponible, iniciar.ps1 ejecuta arranque/instalar.ps1 usando el ejecutable pwsh detectado. El instalador pregunta el modo Total o Parcial: Total procesa todos los componentes; Parcial pregunta individualmente por aplicaciones, perfiles y herramientas. Si se acepta YASB, pregunta la versión principal: v2 está implementada y v3 se omite sin cambios.

### Selección

`arranque/instalar.ps1` acepta los componentes `PowerShell`, `Terminal`, `Komorebi`, `OhMyPosh`, `Aplicaciones` y `YASB`, además del parámetro `-Todo`. Sin parámetros pregunta Total/Parcial. El modo Parcial hace una pregunta Sí/No por componente; el modo Total selecciona todos.

- `PowerShell`: copia el perfil al destino `$PROFILE.CurrentUserCurrentHost`, instala módulos declarados y crea una plantilla local de perfil si no existe.
- `Terminal`: detecta la ubicación habitual de `settings.json` en la instalación empaquetada o desempaquetada y copia la configuración compartida.
- `Komorebi`: copia la configuración principal y generada, instala el archivo `whkdrc` y configura `KOMOREBI_CONFIG_HOME` para el usuario.
- `OhMyPosh`: copia el tema a `$HOME/.config/dotfiles/oh-my-posh/n9p.omp.json`.
- `Aplicaciones`: instala las aplicaciones que falten según WinGet y paquetes/aplicaciones.json.
- `YASB`: administra exclusivamente YASB v2 mediante arranque/modulos/yasb.ps1.
- `-Todo`: ejecuta todas las opciones sin preguntas. En el asistente interactivo Total selecciona todos los componentes.

El instalador crea una copia con marca temporal antes de reemplazar un archivo diferente. Si el origen y destino ya tienen el mismo hash, no lo copia de nuevo.

### Actualización

`arranque/actualizar.ps1` intenta actualizar las aplicaciones del manifiesto mediante WinGet, YASB v2 mediante su módulo específico y los módulos PowerShell ya instalados mediante `Update-Module`. No equivale a actualizar el sistema completo. Si una aplicación no está instalada o no tiene actualización, WinGet puede devolver un código distinto de cero; revisa el resultado por elemento.

#### YASB v2

paquetes/yasb.json declara el paquete WinGet AmN.yasb, el repositorio amnweb/yasb, la rama mayor 2 y la ubicación predeterminada de configuración .config/yasb. El módulo consulta la API de releases de GitHub, filtra versiones estables 2.x (excluye borradores y prereleases), comprueba que WinGet ofrece esa versión exacta y evita downgrades o cambios entre versiones principales. La instalación existente se detecta mediante las entradas de desinstalación del Registro de Windows; si detecta varias entradas o no puede interpretar la versión, se detiene para evitar duplicados.

Antes de actualizar una instalación v2, respalda el contenido existente de la carpeta de configuración en $HOME/.config/dotfiles/copias/yasb/. La instalación inicial no sobrescribe una carpeta de configuración existente. No hay todavía configuración YASB versionada en windows/yasb/; el módulo administra el programa y conserva la configuración local, pero no aplica temas ni archivos config.yaml del repositorio.

Limitación de detección: el inventario actual del módulo se basa en las entradas de desinstalación de Windows. Instalaciones portables o gestionadas por otros mecanismos que no registren esa entrada necesitan ampliar la detección antes de poder garantizar que no se duplique la aplicación.

## Inicio de Komorebi

`arranque/iniciar-komorebi.ps1` establece `KOMOREBI_CONFIG_HOME` en `$HOME/.config/komorebi`, comprueba si el proceso ya está activo y ejecuta `komorebic start --await-configuration` cuando corresponde. El perfil de PowerShell no inicia Komorebi automáticamente.

## Personalización local

El perfil compartido carga, si existe, `$HOME/.config/dotfiles/perfil.local.ps1`. El instalador copia `windows/powershell/perfil.local.ejemplo.ps1` como plantilla `perfil.local.ejemplo.ps1` dentro de esa carpeta. El archivo real `perfil.local.ps1` está excluido por `.gitignore`.

Las rutas de desarrollo, alias específicos, comandos privados y hosts deben permanecer en el archivo local. Nunca copies datos de una máquina al perfil común por comodidad.

## Convenciones de configuración

- Mantén rutas relativas al repositorio para localizar archivos de origen en scripts.
- Calcula destinos de usuario desde `$HOME`, `$env:LOCALAPPDATA` o `$PROFILE`; no presupongas un nombre de usuario ni una letra de unidad.
- Mantén el perfil compartido compatible con PowerShell 5.1 cuando sea posible; prueba también con PowerShell 7, que es la opción recomendada.
- Conserva los GUID de Windows Terminal si no se modifica deliberadamente la identidad del perfil.
- Mantén el nombre `komorebi.generado.ps1` coherente entre el archivo versionado, el script principal y el instalador.
- WHKD debe referirse al ejecutable `whkd`, nunca a `swhkd`.
- No edites reglas generadas como si fueran configuración manual sin revisar su procedencia y el flujo de regeneración.

## Validación y automatización

`pruebas/validar.ps1` realiza comprobaciones estáticas:

- existencia de archivos obligatorios;
- sintaxis JSON de los manifiestos y de Windows Terminal;
- análisis sintáctico de archivos PowerShell mediante el parser integrado;
- referencia de Komorebi a su archivo generado;
- coherencia del ejecutable WHKD;
- identificadores WinGet duplicados o vacíos;
- detección de rutas y datos particulares en configuraciones compartidas;
- enlaces relativos del README;
- existencia, metadatos y sincronización de skills entre `.agents/skills/` y `.claude/skills/`.

El workflow `.github/workflows/validar.yml` ejecuta ese script con `pwsh` en `windows-latest` para push, pull request y ejecución manual. El workflow no instala las aplicaciones, no reemplaza configuraciones del runner y no inicia Komorebi.

Una validación verde no demuestra que WinGet, PSGallery o las aplicaciones externas funcionen en el equipo personal. Distingue siempre entre análisis estático, CI remota y prueba de instalación real.

## Limitaciones conocidas y evolución

- No hay todavía configuración Linux versionada.
- Las fuentes se instalan manualmente.
- YASB v2 se instala y actualiza, pero todavía no tiene una configuración versionada en windows/yasb/.
- La detección de YASB solo contempla instalaciones registradas en el Registro de Windows.
- Las aplicaciones generales usan versiones disponibles en WinGet, no versiones fijadas; YASB se restringe a la rama estable 2.x y consulta la última release correspondiente.
- El instalador no realiza una prueba integral sobre una máquina Windows limpia.
- La CI comprueba estructura, sintaxis y coherencia, no ejecuta operaciones de instalación ni actualiza programas.
- No hay un sistema de restauración automatizada de copias de seguridad; las copias se conservan para recuperación manual.

Antes de ampliar el soporte Linux, documenta las distribuciones objetivo, sus gestores de paquetes, ubicaciones de configuración y pruebas específicas. No declares compatibilidad hasta contar con configuraciones y validación reproducible.

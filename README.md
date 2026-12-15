<div align="center">

```ocaml
NUNCA OMITIR / IGNORAR / EVITAR LEERME
```

</div>

<h1 align="center">
  <br>
    <a href="https://github.com/ninpl/dotfiles"><img src="./res/logo.png" alt="LogoRepo" width="300"></a>
      <br>
      dotfiles
  <br>
</h1>

<p align="center">
  <a href="https://releases.ubuntu.com/20.04/">
    <img src="https://img.shields.io/badge/Ubuntu-20%2B-blue" alt="Ubuntu">
  </a>
  <a href="https://www.microsoft.com/es-es/software-download/windows11">
    <img src="https://img.shields.io/badge/Windows-11-blue">
  </a>
</p>

<pre align="center">
  <a href="#configuracion">CONFIGURACION</a> • <a href="#dependencias">DEPENDENCIAS</a> • <a href="#descargar">DESCARGAR</a> • <a href="#colaboradores">COLABORADORES</a> • <a href="#licencia">LICENCIA</a>
</pre>
<h1>
  <a href="#--------">
    <img alt="" align="right" src="https://badges.pufler.dev/visits/owl4ce/dotfiles?style=flat-square&label=&color=000000&logo=github&logoColor=white&labelColor=000000"/>
  </a>
</h1>

<p align="center">
  <sup>
      <img src="./res/idioma.png" width="18" height="18">
      <sup>
            Español,
            <strike>Ingles</strike>,
            <strike>Chino (中文)</strike>
      </sup>
  </sup>
</p>

<p align="center">
  <img src="./res/fondo.png" width=600 alt="Imagen del ejemplo">
</p>

<p align="center">
  <em>Una captura de mi VS Code y la terminal de <a href="https://learn.microsoft.com/es-es/windows/terminal/">Windows</a>.</em>
</p>

## :octocat: ‎ <sup><sub><samp>¡HOLA! ¡GRACIAS POR VENIR!</samp></sub></sup>

<img src="./res/info.png" align="right"
     alt="Info" width="403" height="750">
     
Este repositorio reúne las configuraciones que utilizo personalmente para reproducir mi entorno de trabajo. Actualmente incluye archivos instalables para Windows. El apartado de Linux conserva las herramientas que utilizaba, pero sus configuraciones todavía no están incluidas en el repositorio. El instalador permite seleccionar componentes y crea copias de seguridad antes de reemplazar archivos existentes.

La mayoría fueron escritos desde cero. Algunos detalles:
- **Window Manager** : [Komorebi](https://github.com/LGUG2Z/komorebi) con [AutoHotkey](https://github.com/AutoHotkey/AutoHotkey)!
- **Barra Estado** : [Yasb](https://github.com/amnweb/yasb) unido a [Komorebi](https://github.com/LGUG2Z/komorebi)!
- **IDE Principal** : [Rider](https://www.jetbrains.com/es-es/rider/) con [ReSharper](https://www.jetbrains.com/es-es/resharper/)!
- **IDE Secundario** : [Clion](https://www.jetbrains.com/es-es/clion/) con [ReSharper C++](https://www.jetbrains.com/es-es/resharper-cpp/)!
- **Motor Videojuegos** : [Unity](https://unity.com/) con tema oscuro!
- **Terminal (Emulador)** : [Terminal](https://github.com/microsoft/terminal) con tema dark!
- **Shell** : [Powershell](https://learn.microsoft.com/es-es/powershell/scripting/install/installing-powershell-on-windows?view=powershell-7.3) con [oh-my-posh](https://ohmyposh.dev/)!
- **Lanzador Apps** : [Flow Launcher](https://github.com/Flow-Launcher/Flow.Launcher) con plugins!
- **Visualizador** : [Quick Look](https://github.com/QL-Win/QuickLook) con plugins!

En Linux (referencias de herramientas; las configuraciones todavía no están incluidas):
- **Window Manager** : [Yabai](https://github.com/koekeishiya/yabai) con [AutoHotkey](https://github.com/AutoHotkey/AutoHotkey)!
- **Terminal (Emulador)** : [Fluent Terminal](https://github.com/felixse/FluentTerminal) con tema dual!
- **Shell** : [Zsh](https://www.zsh.org/) con [oh-my-zsh](https://ohmyz.sh/) framework!
- **Git UI** : [Lazygit](https://github.com/jesseduffield/lazygit)!

---

Algunas configuraciones dependen de aplicaciones y módulos externos. El manifiesto de `paquetes/` mantiene sus identificadores y el instalador comprueba qué componentes faltan. Antes de reemplazar un archivo existente, se guarda una copia de seguridad con fecha.

Las rutas, alias y comandos particulares de cada equipo deben añadirse en `$HOME\.config\dotfiles\perfil.local.ps1`. Ese archivo no forma parte del repositorio: utiliza `perfil.local.ejemplo.ps1` como punto de partida y no guardes contraseñas, claves privadas ni credenciales aquí.

Puedes clonar el repositorio y adaptar sus configuraciones. El punto de entrada es iniciar.ps1: comprueba e instala o actualiza PowerShell 7 mediante WinGet y, después, abre el asistente de instalación. El asistente ofrece dos modos: Total, que procesa todos los componentes, y Parcial, que pregunta individualmente si quieres instalar o configurar cada uno. arranque/actualizar.ps1 actualiza los componentes declarados. La validación automática comprueba la sintaxis y las referencias.

<div align="center">

```ocaml
CLIC O TOQUE ❲☰❳ PARA VER EL ESPEJO
```

</div>
<p align="right">
  [<a href="https://gitlab.com/ninpl/dotfiles">espejo</a>]
</p>

## <samp>Configuracion</samp>

Clonar el repositorio:
```powershell
git clone https://github.com/ninpl/dotfiles.git
Set-Location dotfiles
```

Preparar el entorno inicial desde Windows PowerShell 5.1:
```powershell
powershell.exe -NoProfile -File .\iniciar.ps1
```

Este punto de entrada comprueba WinGet e instala o actualiza PowerShell 7 y, cuando está disponible, abre automáticamente el asistente Total / Parcial. También puedes abrirlo directamente desde PowerShell 7:
```powershell
pwsh -NoLogo -NoProfile -File .\arranque\instalar.ps1
```

Instalar todos los componentes declarados:
```powershell
.\arranque\instalar.ps1 -Todo
```

<details>
<summary><b>Terminal & Shell</b></summary>

Instalar el perfil de PowerShell, sus módulos, Windows Terminal y el tema de Oh My Posh:
```powershell
.\arranque\instalar.ps1 -Componentes PowerShell,Terminal,OhMyPosh
```

Instalar las aplicaciones declaradas en `paquetes/aplicaciones.json`:
```powershell
.\arranque\instalar.ps1 -Componentes Aplicaciones
```

El instalador detecta la ubicación de Windows Terminal y guarda una copia del `settings.json` anterior antes de sustituirlo. La fuente `FiraCode Nerd Font` se instala manualmente desde [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts/releases); después, selecciónala en Windows Terminal si no aparece automáticamente.

Reiniciar el perfil de PowerShell:
```powershell
. $PROFILE
```

Actualizar únicamente las aplicaciones y módulos declarados:
```powershell
.\arranque\actualizar.ps1
```
</details>

<details>
<summary><b>YASB v2</b></summary>

YASB se gestiona como un componente independiente mediante el manifiesto paquetes/yasb.json y el módulo arranque/modulos/yasb.ps1. El instalador consulta las versiones estables 2.x publicadas en [amnweb/yasb](https://github.com/amnweb/yasb) y usa el identificador WinGet AmN.yasb con la versión exacta detectada. No instala ni actualiza YASB 3.

En modo Parcial, al aceptar YASB se pregunta qué versión principal quieres usar. La integración disponible actualmente es YASB v2; YASB 3 se omite hasta que tenga un módulo específico. Si YASB v2 ya está actualizado, se omite. Si está instalado en una versión anterior, se respalda la carpeta de configuración antes de actualizarla. El instalador no reemplaza ni genera una configuración YASB: conserva la existente y deja la personalización para una fase posterior.

Para gestionar únicamente YASB v2, ejecuta el instalador con el componente YASB seleccionado mediante el parámetro -Componentes YASB.

</details>

<details>
<summary><b>Komorebi</b></summary>

Instalar las aplicaciones de Komorebi y WHKD junto con sus configuraciones:
```powershell
.\arranque\instalar.ps1 -Componentes Aplicaciones,Komorebi
```

Los archivos se copian en `%USERPROFILE%\.config\komorebi` y `%USERPROFILE%\.config\whkdrc`. El instalador configura `KOMOREBI_CONFIG_HOME` para el usuario actual y conserva copias de los archivos que ya existan.

Iniciar Komorebi manualmente:
```powershell
.\arranque\iniciar-komorebi.ps1
```

Komorebi ya no se inicia cada vez que se abre PowerShell. Así se evita iniciar o duplicar el gestor de ventanas por abrir una terminal.
</details>

Comprobar la sintaxis, los JSON, las rutas locales del README y las configuraciones compartidas:
```powershell
.\pruebas\validar.ps1
```
## <samp>Dependencias</samp>

| Nombre | Version | Licencia |
|:---|:---|:---|
| [PowerShell](https://github.com/PowerShell/PowerShell) | Última disponible en WinGet | MIT |
| [Windows Terminal](https://github.com/microsoft/terminal) | Última disponible en WinGet | MIT |
| [Oh My Posh](https://github.com/JanDeDobbeleer/oh-my-posh) | Última disponible en WinGet | MIT |
| [Komorebi](https://github.com/LGUG2Z/komorebi) | Última disponible en WinGet | Consultar proyecto |
| [WHKD](https://github.com/LGUG2Z/whkd) | Última disponible en WinGet | Consultar proyecto |
| [YASB v2](https://github.com/amnweb/yasb) | Última estable 2.x | MIT |
| [Terminal-Icons](https://github.com/devblackops/Terminal-Icons) | Última estable desde PSGallery | MIT |
| [posh-git](https://github.com/dahlbyk/posh-git) | Última estable desde PSGallery | MIT |
| [FiraCode Nerd Font](https://github.com/ryanoasis/nerd-fonts) | Instalación manual | OFL-1.1 |

Las aplicaciones de WinGet, los módulos de PowerShell, YASB y las fuentes tipográficas se declaran por separado en paquetes/. Las aplicaciones generales siguen el catálogo estable de WinGet; YASB se mantiene expresamente en la rama mayor 2.x para evitar migraciones accidentales a la versión 3. actualizar.ps1 solo intenta actualizar los elementos declarados, no todos los programas del equipo. Las fuentes que requieren instalación manual se identifican en `paquetes/fuentes.json`.
## <samp>Descargar</samp>

El repositorio no necesita un instalador binario: clona la rama principal y ejecuta iniciar.ps1 desde Windows PowerShell 5.1. El script prepara PowerShell 7 y abre automáticamente el asistente Total/Parcial. Las [releases](https://github.com/ninpl/dotfiles/releases) se mantienen disponibles para futuras versiones empaquetadas. 
  
## <samp>Colaboradores</samp>

1. ¡Haz un fork del repositorio!
2. Crea tu rama de características: `git checkout -b nueva-funcion`
3. Confirma los cambios: `git commit -am 'Añadir configuración'`
4. Sube la rama: `git push origin nueva-funcion`
5. Abre una pull request.

El proyecto está mantenido por [N9+](https://github.com/ninpl) con ayuda de los colaboradores ([lista](https://github.com/ninpl/dotfiles/graphs/contributors)).

<a href="https://github.com/ninpl/dotfiles/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=ninpl/dotfiles" />
</a>

## <samp>Agradecimientos</samp>

|           |   | Inspiración y Recursos     |         |    Licencia        |
|:---------:|:-:|:-------------------------------|:--------------------|:----------:|
|  Readme | 1 | [Harry Kurn](https://github.com/owl4ce)  |   |   [GPL-3.0](https://github.com/owl4ce/dotfiles/blob/ng/LICENSE)         |
|  contributors-img  | 2 | [Suguru Inatomi](https://github.com/lacolaco)         |   | Sin Licencia |
|  Shields  | 3 | [Thaddée Tyl](https://github.com/espadrine)         |   | [CC0 LICENSE](https://github.com/badges/shields/blob/master/LICENSE) |

## <samp>Politica de seguridad</samp>

[Leer](./SECURITY.md).

## <samp>Licencia</samp>

<pre align="center">
  <a href="https://github.com/ninpl/dotfiles/blob/main/LICENSE">MIT</a> • <a href="https://ninpl.com">ninpl.com</a> • <a href="https://github.com/ninpl">@ninpl</a>
</pre>

<pre align="center">
  <a href="#readme">VOLVER ARRIBA</a>
</pre>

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

## :octocat: ‎ <sup><sub>DOTFILES · NINEPLUS</sub></sup>

Este repositorio está reconstruyendo su instalador personal de Windows para centralizar programas y configuraciones, detectar lo que ya existe y evitar reinstalaciones o sobrescrituras innecesarias.

El sistema activo está empezando desde una base reducida: **PowerShell 7 obligatorio y YASB v2 como primer componente gestionado**. Los archivos de configuraciones anteriores se conservan en el repositorio, pero no participan en el asistente ni se aplican.

## <samp>Configuracion</samp>

Clona el repositorio:

~~~powershell
git clone https://github.com/ninpl/dotfiles.git
Set-Location dotfiles
~~~

Ejecuta el punto de entrada desde Windows PowerShell 5.1:

~~~powershell
powershell.exe -NoProfile -File .\iniciar.ps1
~~~

iniciar.ps1 comprueba Windows y WinGet, instala o actualiza PowerShell 7 de forma obligatoria y, cuando está disponible, abre automáticamente el asistente.

También puedes abrir el asistente desde una sesión de PowerShell 7:

~~~powershell
pwsh -NoLogo -NoProfile -File .\arranque\instalar.ps1
~~~

### Modos de instalación

El asistente ofrece dos modos:

| Modo | Comportamiento |
|---|---|
| Total | Diagnostica YASB y ejecuta la instalación o actualización pendiente sin pedir otra confirmación. |
| Parcial | Diagnostica primero y pregunta solo si YASB necesita instalarse o actualizarse. |

Si YASB v2 ya está actualizado, ambos modos lo detectan y lo omiten. En Parcial no aparecen preguntas adicionales cuando no hay nada que hacer.

Puedes indicar el modo directamente:

~~~powershell
.\arranque\instalar.ps1 -Modo Total
.\arranque\instalar.ps1 -Modo Parcial
~~~

### YASB v2

YASB se gestiona mediante el manifiesto paquetes/yasb.json y el módulo arranque/modulos/yasb.ps1. El paquete oficial de WinGet es AmN.yasb.

El módulo consulta las releases oficiales de amnweb/yasb, excluye borradores y versiones preliminares y selecciona la release estable más reciente de la rama 2.x. Antes de instalar o actualizar comprueba que WinGet ofrece exactamente esa versión. No cambia a YASB 3 ni realiza degradaciones.

Durante una actualización, si YASB está abierto, el módulo lo cierra mediante su CLI oficial (`yasbc.exe stop --silent`). Si no responde, intenta `stop --force --silent`. Si no puede localizar la CLI o el proceso no termina, cancela la actualización. El backup se hace después del cierre para copiar los archivos sin que la aplicación los esté modificando. Al terminar, vuelve a abrir YASB solo si ya estaba abierto antes; si estaba cerrado, permanece cerrado. El instalador no usa `taskkill` ni finaliza el proceso directamente.

El diagnóstico detecta la instalación MSI por su nombre registrado, YASB Reborn. Si encuentra varias instalaciones, una versión que no puede interpretar o un ejecutable/proceso no asociado a una instalación MSI reconocida, se detiene para evitar crear una copia duplicada.

La configuración existente se conserva. Antes de actualizar, se crea una copia de seguridad fuera del repositorio en:

~~~text
%USERPROFILE%\.config\dotfiles\copias\yasb\
~~~

La ubicación de configuración se obtiene de YASB_CONFIG_HOME cuando está definida; en caso contrario se utiliza:

~~~text
%USERPROFILE%\.config\yasb\
~~~

El repositorio reserva `windows/yasb/v2/` como ubicación fuente de la configuración propia de YASB. Allí estarán el `config.yaml` y el `styles.css` base, mientras que los paquetes de temas completos se guardarán en `windows/yasb/v2/temas/`. La estructura está preparada, pero todavía no se han añadido archivos de configuración ni temas personales.

Esta carpeta del repositorio no es el directorio activo que lee YASB. La aplicación continúa usando `%USERPROFILE%\\.config\\yasb\\` o la ruta indicada por `YASB_CONFIG_HOME`. Por ahora no hay sincronización, copia automática, enlace simbólico ni aplicación de temas desde dotfiles: el instalador solo gestiona el programa y conserva la configuración existente.

- [Organización de la configuración YASB v2](./windows/yasb/v2/README.md)
- [Catálogo local de temas](./windows/yasb/v2/temas/README.md)

Los archivos `.env` y los secretos de widgets no deben versionarse. Se mantienen en el directorio activo local de YASB.

### Actualizaciones

El actualizador solo administra YASB v2:

~~~powershell
.\arranque\actualizar.ps1
~~~

Primero muestra el diagnóstico. Solo solicita confirmación cuando detecta una versión estable v2 posterior. Si YASB no está instalado, no lo instala; si ya está actualizado, no pregunta.
Si YASB estaba activo, el actualizador restaura ese estado al finalizar; no inicia la aplicación cuando estaba cerrada.

### Validación

Las comprobaciones automáticas analizan la sintaxis de PowerShell, los JSON, el alcance activo del instalador, las referencias locales y la sincronización de skills:

~~~powershell
pwsh -NoProfile -File .\pruebas\validar.ps1
~~~

## <samp>Dependencias</samp>

| Nombre | Uso |
|:---|:---|
| Windows 10 / 11 | Sistema operativo activo |
| Windows PowerShell 5.1 | Ejecutar el bootstrap inicial |
| PowerShell 7 | Motor obligatorio del instalador |
| WinGet | Instalar y actualizar paquetes |
| YASB v2 | Primer componente gestionado |

El instalador solo consulta los manifiestos declarados por los módulos activos. No realiza actualizaciones globales del sistema ni instala programas que no formen parte del alcance actual.

## <samp>Descargar</samp>

Clona la rama principal y ejecuta iniciar.ps1 desde Windows PowerShell 5.1. El bootstrap prepara PowerShell 7 y abre el asistente Total/Parcial.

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

# Instrucciones para agentes

## Lectura obligatoria

Antes de realizar cualquier trabajo:

1. Lee `README.md` para conocer el propósito y los procedimientos públicos del repositorio. Conserva su composición visual y sus apartados; no lo sustituyas por una plantilla.
2. Lee `.agents/CONTEXTO_TECNICO.md` para conocer la estructura, los componentes, las rutas de instalación y las limitaciones reales.
3. Identifica las skills relevantes de `.agents/skills/` y lee sus archivos `SKILL.md` completos. Si trabajas con Claude, utiliza las copias de `.claude/skills/` y mantenlas sincronizadas.
4. Inspecciona los archivos, manifiestos, scripts y workflows afectados antes de modificarlos.

## Identidad y alcance

`ninpl/dotfiles` contiene configuraciones personales para reproducir un entorno de trabajo. La implementación versionada actual prepara PowerShell 7 y permite instalar o configurar componentes de Windows: PowerShell, Windows Terminal, Oh My Posh, Komorebi, WHKD, aplicaciones declaradas y YASB v2. El README conserva referencias a herramientas Linux, pero todavía no hay configuraciones ni instalador Linux en el repositorio.

Este repositorio no es un instalador genérico de todo el equipo, un gestor de paquetes universal ni un proyecto de despliegue web. Mantén su alcance en configuraciones, dependencias declaradas, instalación selectiva, actualización controlada y validación.

## Skills disponibles

- `.agents/skills/dotfiles-arquitectura/SKILL.md`
- `.agents/skills/dotfiles-powershell/SKILL.md`
- `.agents/skills/dotfiles-terminal/SKILL.md`
- `.agents/skills/dotfiles-komorebi/SKILL.md`
- `.agents/skills/dotfiles-paquetes/SKILL.md`
- `.agents/skills/dotfiles-instalacion/SKILL.md`
- `.agents/skills/dotfiles-seguridad/SKILL.md`
- `.agents/skills/dotfiles-pruebas/SKILL.md`

Las mismas ocho skills se mantienen en `.claude/skills/`. La validación comprueba que las copias sean idénticas.

## Criterios de desarrollo

- Escribe instrucciones, documentación, comentarios nuevos y mensajes de mantenimiento en español. Conserva los nombres propios, comandos, parámetros y APIs originales cuando corresponda.
- Respeta los nombres y la organización existentes: `arranque/`, `paquetes/`, `pruebas/` y `windows/`. No reintroduzcas nombres genéricos en inglés para carpetas nuevas.
- Mantén las configuraciones compartidas libres de rutas absolutas, nombres de usuario, direcciones privadas, credenciales y particularidades de una sola máquina.
- Las personalizaciones locales de PowerShell deben vivir en `$HOME/.config/dotfiles/perfil.local.ps1`, que está excluido de Git. No conviertas el archivo de ejemplo en datos personales reales.
- Conserva el tema, las combinaciones de teclas, los GUID de perfiles y las preferencias existentes salvo que la tarea solicite cambiarlos expresamente.
- Evita dependencias, gestores, capas, plantillas o herramientas adicionales sin una necesidad demostrable.
- No generes configuraciones Linux ficticias ni declares compatibilidad multiplataforma que no esté implementada.
- No reformatees archivos completos como efecto colateral. Realiza cambios pequeños y relacionados con la petición.

## Instalación y cambios en el sistema

- iniciar.ps1 prepara PowerShell 7 obligatoriamente y después lanza el asistente Total/Parcial.
- En modo Parcial, pregunta por cada componente; no instales los que el usuario omita.
- YASB se administra como componente propio y, en esta fase, solo se permite la rama v2.
- La instalación debe ser selectiva. Instala exclusivamente los componentes solicitados y sus dependencias necesarias.
- No uses `-Todo`, no ejecutes `winget upgrade --all` ni instales paquetes ajenos al manifiesto salvo petición explícita.
- No ejecutes instaladores, actualizadores, scripts de inicio de Komorebi ni cambios persistentes de entorno durante la validación automática.
- Antes de reemplazar una configuración existente, conserva su contenido mediante el mecanismo de copia de seguridad del instalador.
- Mantén las operaciones repetibles: una segunda ejecución no debe sobrescribir archivos sin cambios ni duplicar configuración.
- No ejecutes una instalación real en la máquina del usuario sin que la tarea lo solicite.

## Seguridad y privacidad

- No añadas tokens, contraseñas, claves privadas, secretos SSH, archivos `.env` ni datos personales al repositorio, a logs o a ejemplos.
- No imprimas valores sensibles ni solicites al usuario que los copie en archivos versionados.
- Trata rutas, hosts, nombres de usuario y direcciones IP como datos particulares; muévelos a configuración local cuando proceda.
- No descargues ni ejecutes scripts remotos sin inspeccionar su origen y su contenido.
- No añadas despliegues a dominios, servidores, páginas web ni repositorios externos. El workflow de este proyecto valida configuraciones; no publica el entorno.

## Procedimiento de trabajo y validación

1. Define el alcance concreto y las rutas que pueden verse afectadas.
2. Lee las skills relevantes e inspecciona el estado actual de cada archivo.
3. Realiza un bloque pequeño y coherente, sin mezclar refactorizaciones no solicitadas.
4. Ejecuta `./pruebas/validar.ps1` en PowerShell 7 cuando esté disponible.
5. Revisa el diff, los nombres de archivos, las rutas utilizadas, las referencias entre scripts y manifiestos y la idempotencia del cambio.
6. Si una comprobación falla, corrige el origen y repite la validación completa afectada. No ocultes el fallo ni rebajes la prueba para obtener un resultado verde.
7. Distingue entre validación estática, análisis sintáctico, GitHub Actions y ejecución real en un equipo Windows.

No afirmes que una aplicación se ha instalado, que Komorebi ha arrancado o que una configuración funciona en un equipo real si no se ha comprobado allí.

## Cierre

Al terminar, informa de los archivos modificados, el comportamiento afectado, las validaciones ejecutadas, el resultado del workflow remoto y las limitaciones que sigan pendientes.

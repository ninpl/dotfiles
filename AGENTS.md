# Instrucciones para agentes

## Lectura obligatoria

Antes de realizar cualquier trabajo:

1. Lee README.md para conocer el propósito y los procedimientos públicos del repositorio. Conserva su composición visual y sus apartados.
2. Lee .agents/CONTEXTO_TECNICO.md para conocer la estructura y el alcance realmente activo.
3. Identifica las skills relevantes de .agents/skills/ y lee sus archivos SKILL.md completos. Si trabajas con Claude, utiliza las copias de .claude/skills/ y mantenlas sincronizadas.
4. Inspecciona los archivos, manifiestos, scripts y workflows afectados antes de modificarlos.

## Identidad y alcance

ninpl/dotfiles es un repositorio personal para reproducir y mantener un entorno Windows de forma controlada.

El sistema de instalación se está reconstruyendo de forma incremental. Su alcance activo actual es deliberadamente reducido:
- iniciar.ps1 prepara PowerShell 7 de forma obligatoria.
- arranque/instalar.ps1 administra exclusivamente YASB v2.
- arranque/actualizar.ps1 actualiza exclusivamente instalaciones existentes de YASB v2.
- paquetes/yasb.json es el único manifiesto consumido por el instalador y el actualizador activos.

Hay archivos y manifiestos de configuraciones anteriores que se conservan en el repositorio. Son material inactivo: no deben aparecer en el asistente, instalarse, actualizarse ni aplicarse hasta que el usuario solicite expresamente recuperar cada componente.

No conviertas el repositorio en un gestor universal de paquetes ni declares compatibilidad Linux sin una implementación real.

## Skills activas

- .agents/skills/dotfiles-arquitectura/SKILL.md
- .agents/skills/dotfiles-powershell/SKILL.md
- .agents/skills/dotfiles-paquetes/SKILL.md
- .agents/skills/dotfiles-instalacion/SKILL.md
- .agents/skills/dotfiles-seguridad/SKILL.md
- .agents/skills/dotfiles-pruebas/SKILL.md
- .agents/skills/dotfiles-yasb/SKILL.md

Las skills antiguas de componentes que todavía no forman parte del instalador se conservan como referencia, pero no amplían el alcance activo. Las skills tienen copias en .claude/skills/; la validación comprueba su sincronización.

## Criterios de desarrollo

- Escribe instrucciones, documentación, comentarios nuevos y mensajes de mantenimiento en español.
- Respeta los nombres y la organización existentes: arranque/, paquetes/, pruebas/ y windows/.
- Mantén las configuraciones compartidas libres de rutas absolutas personales, credenciales y datos particulares de una máquina.
- No borres ni muevas archivos de configuración heredados como parte de una modificación del instalador, salvo petición expresa.
- Evita dependencias, gestores, capas o herramientas adicionales sin una necesidad demostrable.
- No generes configuraciones Linux ficticias ni declares compatibilidad multiplataforma que no esté implementada.
- No reformatees archivos completos como efecto colateral.

## Instalación y cambios en el sistema

- PowerShell 7 es un requisito obligatorio: iniciar.ps1 debe instalarlo o actualizarlo antes de abrir el asistente.
- El único componente de software gestionado actualmente es YASB v2.
- El modo Total diagnostica y ejecuta las operaciones pendientes de YASB sin preguntar por cada operación.
- El modo Parcial diagnostica primero y solo pregunta si YASB necesita instalarse o actualizarse. Si ya está actualizado, no debe hacer preguntas adicionales.
- No preguntes por componentes aplazados ni consumas sus manifiestos desde el flujo activo.
- YASB debe mantenerse en la rama mayor v2: consulta releases estables, excluye borradores y prereleases y nunca degrada ni cambia de versión principal.
- Detecta la instalación existente antes de instalar. Si la detección es ambigua, la versión no se puede interpretar o aparece una instalación no registrada, detente en lugar de crear una copia duplicada.
- La ubicación fuente versionada de YASB v2 es `windows/yasb/v2/`: `config.yaml` y `styles.css` en la raíz; cada tema completo vive en `temas/<slug>/` con ambos archivos y un README.
- La fuente versionada es independiente del directorio activo de YASB (`%USERPROFILE%\\.config\\yasb\\` o `YASB_CONFIG_HOME`). No establezcas la variable de entorno hacia el repositorio ni copies, enlaces o apliques esta fuente automáticamente hasta que exista una tarea de sincronización explícita y validada.
- Mientras no haya una configuración propia aprobada en `windows/yasb/v2/`, no generes archivos de configuración personales ni sustituyas los archivos activos del usuario.
- No añadas archivos `.env`, tokens ni secretos de widgets al repositorio; mantenlos fuera de la fuente versionada.
- Antes de actualizar YASB, respalda la configuración existente. No borres copias anteriores.
- Antes de actualizar, si YASB está activo, detenlo con `yasbc.exe stop --silent`; espera a que termine y usa `stop --force --silent` solo como fallback. Si la CLI no está disponible o el proceso no termina, cancela la actualización.
- Realiza el backup después de detener el proceso. Al finalizar, reinicia YASB únicamente si estaba activo antes; intenta restaurarlo también cuando la actualización falle. No uses `Stop-Process` ni `taskkill`.
- Una instalación nueva o una actualización de YASB que estaba cerrado no debe iniciar la aplicación automáticamente.
- No uses winget upgrade --all ni actualices programas ajenos al módulo activo.
- No ejecutes instaladores ni actualizadores durante validaciones, builds o workflows.
- No ejecutes una instalación real en el equipo personal sin que la tarea lo solicite.

## Seguridad y privacidad

- No añadas tokens, contraseñas, claves privadas, secretos SSH, archivos .env ni datos personales al repositorio o a logs.
- No imprimas valores sensibles ni solicites que se copien en archivos versionados.
- No descargues ni ejecutes scripts remotos sin inspeccionar su origen y su contenido.
- Las copias de seguridad pueden contener rutas o datos personales; deben mantenerse fuera del repositorio.
- No añadas despliegues a dominios, servidores o repositorios externos.

## Procedimiento de trabajo y validación

1. Define el alcance concreto y las rutas que pueden verse afectadas.
2. Lee las skills relevantes e inspecciona el estado actual de cada archivo.
3. Realiza un bloque pequeño y coherente.
4. Ejecuta ./pruebas/validar.ps1 en PowerShell 7 cuando esté disponible.
5. Revisa sintaxis, rutas, referencias, seguridad, idempotencia y límites de componentes activos.
6. Si una comprobación falla, corrige el origen y repite la validación. No ocultes el fallo ni rebajes la prueba.
7. Distingue entre validación estática, análisis sintáctico, GitHub Actions y ejecución real en Windows.

No afirmes que una aplicación se ha instalado o que una configuración funciona en un equipo real si no se ha comprobado allí.

## Cierre

Informa de los archivos modificados, el comportamiento afectado, las validaciones ejecutadas, el resultado del workflow remoto y las limitaciones pendientes.

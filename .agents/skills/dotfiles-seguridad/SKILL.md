---
name: dotfiles-seguridad
description: Proteger configuraciones personales evitando filtraciones de credenciales, rutas locales y ejecución remota no revisada.
---

# Seguridad y privacidad

## Datos que nunca deben versionarse
- Contraseñas, tokens, claves privadas, claves SSH y archivos de credenciales.
- Archivos `.env` y exportaciones que contengan secretos.
- Rutas absolutas personales, nombres de usuario, nombres de equipo, direcciones IP privadas y destinos SSH personales.
- Configuraciones locales de `perfil.local.ps1` o `ajustes.local.json`.

## Separación de configuración
- La configuración compartida contiene valores genéricos y portables.
- Las personalizaciones particulares se guardan en `$HOME/.config/dotfiles/perfil.local.ps1`.
- Mantén el archivo real ignorado por `.gitignore`; versiona únicamente la plantilla de ejemplo.
- Antes de mover un valor a configuración local, comprueba que el perfil compartido puede iniciar sin él.

## Instalación y ejecución
- Inspecciona URLs, scripts y paquetes externos antes de introducirlos.
- No descargues y ejecutes scripts con `iwr | iex` ni equivalentes.
- No ejecutes instaladores en CI ni cambies perfiles, variables de entorno o procesos del runner.
- Las copias de seguridad pueden contener rutas o datos personales: mantenlas fuera del repositorio.
- No publiques contenido de archivos locales en logs de validación.

## Revisión de cambios
- Busca rutas `C:\Users\`, `C:\dev`, nombres de usuario, hosts, IP y comandos SSH antes de aceptar cambios.
- Revisa también archivos JSON y scripts, no solo perfiles PowerShell.
- No trates el hecho de que un dato ya esté en Git como permiso para propagarlo a nuevos archivos.
- Si detectas un secreto expuesto, no lo copies en la incidencia ni en el informe; indica la ruta afectada y recomienda revocarlo si aplica.

## Informe
Describe qué categorías de datos se han comprobado. No afirmes que un análisis detecta todos los secretos posibles: la búsqueda estática no sustituye un escáner especializado ni la revisión manual.

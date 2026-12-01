---
name: dotfiles-terminal
description: Mantener Windows Terminal portable, sus perfiles, combinaciones de teclas, esquemas y referencias a fuentes.
---

# Windows Terminal

## Archivo principal
`windows/terminal/settings.json` contiene la configuración versionada de Windows Terminal. El instalador detecta la ubicación habitual de los ajustes empaquetados o desempaquetados y crea una copia de seguridad antes de reemplazarlos.

## Reglas de mantenimiento
- Conserva los esquemas de color, acciones, combinaciones de teclas, dimensiones y preferencias existentes salvo petición expresa.
- No introduzcas `C:\Users\...`, letras de unidad privadas, carpetas personales, iconos en rutas locales ni nombres de equipo.
- No fuerces `elevate` ni un directorio de inicio particular en una configuración compartida.
- Conserva el GUID de `defaultProfile` y comprueba que siga correspondiendo a un perfil existente en `profiles.list`.
- Conserva los GUID individuales de los perfiles salvo que se esté migrando deliberadamente su identidad.
- No elimines esquemas o perfiles que puedan ser utilizados por otras configuraciones sin buscar sus referencias.
- Mantén el JSON válido y evita comentarios que el formato JSON no admita.

## Fuentes
`FiraCode Nerd Font` se declara en `paquetes/fuentes.json` y se instala manualmente. No supongas que la fuente está instalada ni descargues paquetes de fuentes automáticamente. Documenta el nombre exacto de familia que debe seleccionarse.

## Instalación
El destino de Windows Terminal depende de si se usa la aplicación empaquetada o una instalación desempaquetada. No fijes una única ruta de usuario. Antes de cambiar la lógica de detección, revisa ambos candidatos y comprueba que el directorio destino se crea cuando corresponde.

## Validación
- Ejecuta `ConvertFrom-Json` sobre el archivo completo.
- Comprueba que `defaultProfile` existe en la lista de perfiles.
- Comprueba que los GUID no estén duplicados.
- Busca rutas absolutas y valores locales.
- No confundas JSON válido con una prueba de carga real en Windows Terminal.

---
name: dotfiles-arquitectura
description: Mantener la estructura, las convenciones y las responsabilidades reales del repositorio dotfiles sin romper instalaciones ni referencias.
---

# Arquitectura de dotfiles

## Estructura vigente
El repositorio usa `iniciar.ps1` en la raíz como punto de entrada obligatorio: prepara PowerShell 7 y abre el asistente. `arranque/` contiene el instalador Total/Parcial, el actualizador y módulos específicos; `paquetes/` declara aplicaciones, módulos y fuentes; `pruebas/` valida la coherencia; `windows/` contiene configuraciones por herramienta.

Las instrucciones viven en `AGENTS.md`, `CLAUDE.md` y `.github/copilot-instructions.md`. El contexto técnico está en `.agents/CONTEXTO_TECNICO.md`. Las skills originales viven en `.agents/skills/` y sus copias de Claude en `.claude/skills/`.

## Reglas de organización
- Usa nombres de carpetas en español para las nuevas áreas del repositorio: `arranque`, `paquetes`, `pruebas`.
- Agrupa configuraciones por sistema y aplicación; no mezcles perfiles, manifiestos y scripts de instalación.
- Cada módulo con ciclo de vida propio puede tener un script en `arranque/modulos/` y un manifiesto propio en `paquetes/`.
- YASB se administra actualmente como módulo independiente y queda limitado a v2.
- No crees carpetas `linux/` ni declares soporte Linux hasta que existan configuraciones y procedimientos verificables.
- Conserva rutas y nombres de archivos que tengan consumidores en scripts, documentación o herramientas externas.
- Evita crear capas, generadores o abstracciones para una tarea que pueda resolverse manteniendo el patrón actual.

## Cambios estructurales
Antes de mover o renombrar un archivo:
1. Busca todas sus referencias en scripts, README, manifiestos, workflows y archivos de configuración.
2. Comprueba también destinos de instalación y nombres que espera cada aplicación.
3. Actualiza todos los consumidores en el mismo cambio.
4. Ejecuta `pruebas/validar.ps1` y revisa el árbol final.

## Documentación y skills
- `AGENTS.md` define reglas generales, no duplicados de cada skill.
- `.agents/CONTEXTO_TECNICO.md` describe implementación observada y limitaciones.
- Cada skill debe tener alcance concreto y procedimientos accionables.
- Mantén cada `SKILL.md` idéntico entre `.agents/skills/` y `.claude/skills/`.
- Si cambia estructura, instalador o CI, actualiza el contexto técnico y las pruebas relacionadas.

## Límites
No conviertas dotfiles en un gestor universal de estaciones de trabajo. No añadas un despliegue web, un backend o herramientas ajenas a las configuraciones personales. Prioriza cambios pequeños, reversibles y trazables.

---
name: dotfiles-arquitectura
description: Mantener la estructura y el alcance real del instalador incremental de dotfiles.
---

# Arquitectura de dotfiles

## Alcance activo

El sistema se está reconstruyendo de forma incremental. Actualmente solo están activos:
- iniciar.ps1: bootstrap obligatorio de PowerShell 7.
- arranque/instalar.ps1: asistente Total/Parcial para YASB v2.
- arranque/actualizar.ps1: actualización controlada de YASB v2.
- arranque/modulos/yasb.ps1: lógica específica de diagnóstico, detección, instalación, actualización y backup.
- paquetes/yasb.json: manifiesto activo de YASB.
- pruebas/validar.ps1: validación estática del repositorio.

Las configuraciones y manifiestos de versiones anteriores del repositorio se conservan, pero están inactivos. No deben aparecer en los menús, ser consumidos por los scripts activos ni volver a instalarse por defecto.

## Reglas de organización

- Mantén arranque/, paquetes/ y pruebas/ como áreas principales.
- Guarda la configuración fuente de YASB v2 en windows/yasb/v2/, separada del directorio activo de la aplicación.
- Los temas se organizan como paquetes autocontenidos en windows/yasb/v2/temas/<slug>/ con config.yaml, styles.css y README.md; assets/ es opcional.
- La existencia de la configuración fuente no implica que el instalador la copie, enlace o aplique. Esa integración requiere una tarea independiente.
- Cada nuevo programa debe incorporarse de forma individual, con diagnóstico, manifiesto y lógica propios cuando lo necesite.
- No añadas un programa al flujo Total/Parcial hasta que su detección y su instalación estén implementadas y validadas.
- No uses el manifiesto antiguo de aplicaciones como inventario global ni como fuente de instalaciones del nuevo sistema.
- No generes soporte Linux ni compatibilidad multiplataforma sin implementación real.

## Cambios estructurales

Antes de mover o renombrar un archivo:
1. Busca referencias en scripts, documentación, manifiestos, workflows y configuración.
2. Comprueba también destinos y rutas de instalación.
3. Actualiza los consumidores en el mismo cambio.
4. Ejecuta pruebas/validar.ps1 y revisa el árbol final.

## Documentación y skills

- AGENTS.md contiene las reglas comunes.
- .agents/CONTEXTO_TECNICO.md describe lo implementado y las limitaciones.
- Mantén idénticas las skills de .agents/skills/ y .claude/skills/.
- Si cambia el alcance del instalador, actualiza README, AGENTS, contexto y validación.

## Límites

No conviertas el proyecto en un gestor universal. No añadas despliegue web, backend o herramientas ajenas a las configuraciones personales. Prioriza cambios reversibles y trazables.

---
name: dotfiles-pruebas
description: Validar configuraciones, scripts, manifiestos, rutas y coherencia de las instrucciones sin realizar instalaciones destructivas.
---

# Pruebas de dotfiles

## Validación automatizada actual
`pruebas/validar.ps1` comprueba:
- Existencia del punto de entrada `iniciar.ps1` en la raíz y ausencia del antiguo `arranque/preparar-powershell.ps1`.
- Archivos obligatorios y estructura esperada.
- JSON de manifiestos y Windows Terminal.
- Sintaxis PowerShell mediante `System.Management.Automation.Language.Parser`.
- Referencia entre el script principal de Komorebi y su configuración generada.
- Nombres de proceso/comando de WHKD.
- IDs WinGet vacíos o duplicados.
- Manifiesto independiente de YASB y su limitación a la rama mayor 2.
- Presencia del módulo YASB, selección Total/Parcial y sincronización de skills.
- Detección de rutas personales en configuraciones Windows compartidas.
- Enlaces relativos del README.
- Presencia, metadatos y equivalencia SHA-256 de las skills en `.agents/` y `.claude/`.

## Comandos
Desde la raíz, en PowerShell 7:
```powershell
pwsh -NoProfile -File ./pruebas/validar.ps1
```

GitHub Actions ejecuta `./pruebas/validar.ps1` con PowerShell 7 en `windows-latest` para push, pull request y ejecución manual.

## Método de iteración
1. Ejecuta la validación antes de modificar para conocer el estado inicial.
2. Cambia un bloque pequeño.
3. Ejecuta análisis sintáctico y pruebas pertinentes.
4. Revisa logs completos si falla; corrige la causa, no el umbral de la prueba.
5. Repite la validación después de la corrección.
6. Recupera el árbol remoto y comprueba que no falten archivos, que no haya rutas rotas y que los espejos de skills coincidan.
7. Informa del commit y del resultado real del workflow.

## Límites de lo que se prueba
- Parsear un script no demuestra que sus comandos funcionen en una máquina personal.
- Validar JSON no demuestra que Windows Terminal acepte todas las opciones en la versión instalada.
- La CI no instala WinGet, módulos, fuentes ni aplicaciones, tampoco inicia Komorebi, WHKD o YASB.
- No hay una prueba de instalación integral en una máquina Windows limpia.
- Una ejecución remota pendiente no es una ejecución aprobada.

## Seguridad de pruebas
No pruebes sobrescrituras sobre archivos reales del usuario. Usa directorios temporales y contenido sintético. Nunca añadas credenciales ni datos privados a fixtures.

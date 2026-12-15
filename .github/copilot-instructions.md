# Instrucciones para GitHub Copilot

Antes de modificar el repositorio, lee AGENTS.md y .agents/CONTEXTO_TECNICO.md. Consulta las skills relevantes de .agents/skills/ y mantén sus copias de .claude/skills/ sincronizadas.

El sistema activo está en reconstrucción incremental: PowerShell 7 es obligatorio y YASB v2 es el único componente de software gestionado actualmente. El modo Parcial solo debe preguntar por acciones necesarias; el modo Total ejecuta las acciones pendientes sin confirmaciones adicionales.

No reactives ni añadas al asistente componentes o configuraciones heredadas que estén fuera del alcance activo. No ejecutes instaladores ni actualizadores durante pruebas automatizadas. No afirmes que una instalación real ha sido probada cuando solo se ha validado sintaxis o CI.

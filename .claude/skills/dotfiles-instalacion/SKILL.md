---
name: dotfiles-instalacion
description: Modificar la instalación y actualización selectiva con copias de seguridad, idempotencia y límites claros de efectos secundarios.
---

# Instalación y actualización

## Scripts actuales
- `iniciar.ps1`: punto de entrada obligatorio; prepara PowerShell 7 con WinGet y después abre el asistente.
- `arranque/instalar.ps1`: pregunta Total/Parcial; Parcial pregunta por cada componente y Total procesa todos. También acepta `-Componentes` y `-Todo`.
- `arranque/modulos/yasb.ps1`: gestiona instalación y actualización de YASB v2.
- `arranque/actualizar.ps1`: actualiza solo aplicaciones y módulos declarados.
- `arranque/iniciar-komorebi.ps1`: inicia Komorebi manualmente.

## Reglas obligatorias
- PowerShell 7 es un requisito obligatorio del flujo inicial; no ofrecer omitir su preparación.
- En modo Parcial, pregunta Sí/No antes de cada componente. No instales ni configures los omitidos.
- Si el usuario acepta YASB, pregunta por la versión principal. v2 es la única integrada; v3 debe omitirse sin tocar el sistema.
- En modo Total, procesa todos los componentes y respeta las versiones principales declaradas por sus manifiestos.
- Respeta exactamente los componentes que el usuario haya solicitado.
- No selecciones `-Todo` salvo que se pida una instalación completa.
- No interpretes 'instala PowerShell' como 'instala todos los paquetes'.
- No amplíes una selección a aplicaciones no relacionadas.
- No instales ni actualices software durante validaciones, builds o workflows.
- No ejecutes el instalador en el equipo personal sin autorización expresa para instalar.

## Copias de seguridad e idempotencia
- Calcula destinos mediante `$HOME`, `$env:LOCALAPPDATA` o `$PROFILE`; nunca codifiques usuarios o unidades.
- Comprueba que cada origen existe antes de copiar.
- Crea el directorio destino si no existe.
- Si origen y destino tienen el mismo hash, no realices una copia innecesaria.
- Si el archivo destino es distinto, guarda una copia con fecha antes de reemplazarlo.
- No borres copias anteriores ni configures limpieza automática sin una solicitud expresa.
- Evita duplicar variables de entorno, perfiles, tareas de inicio o procesos.

## WinGet y módulos
- Instala solo IDs que figuren en los manifiestos correspondientes y que falten.
- YASB se declara en `paquetes/yasb.json`; no lo mezcles con la lista genérica de aplicaciones.
- Instala módulos únicamente desde el repositorio y el ámbito declarados.
- Comprueba `$LASTEXITCODE` después de los comandos nativos.
- No continúes silenciosamente tras un fallo de instalación.
- El actualizador no debe convertirse en una actualización global del sistema.

## Pruebas
- Prueba rutas de destino con espacios y directorios inexistentes mediante pruebas controladas.
- Comprueba el comportamiento cuando el destino no existe, ya coincide o contiene una personalización distinta.
- No hagas pruebas destructivas contra las configuraciones reales del usuario.
- Distingue ejecución simulada, validación de sintaxis y aplicación real.

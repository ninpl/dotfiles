# Configuración fuente de YASB v2

Esta carpeta es el origen versionado en `ninpl/dotfiles` para nuestra configuración y nuestros temas de YASB v2. No es el directorio que la aplicación lee directamente.

## Configuración base

Cuando preparemos la configuración personal, los archivos principales irán aquí:

| Archivo | Contenido |
|---|---|
| `config.yaml` | Barras, widgets, posiciones y comportamiento. |
| `styles.css` | Apariencia visual base. |

Estos dos archivos todavía no están creados. No se añade una configuración genérica porque debe reflejar las opciones, widgets y preferencias reales del equipo.

## Temas

Los temas autocontenidos se guardan en `temas/<slug>/`. Consulta [el catálogo de temas](./temas/README.md) para conocer su estructura.

Cada tema conserva juntos `config.yaml` y `styles.css`. De este modo, además de los colores y estilos, se versionan los widgets y la disposición necesarios para reproducir ese diseño.

## Fuente y configuración activa

La carpeta del repositorio no se conecta todavía con YASB. La configuración activa continúa en:

```text
%USERPROFILE%\\.config\\yasb\\
```

o en el directorio indicado por `YASB_CONFIG_HOME`, si está definido.

No cambies `YASB_CONFIG_HOME` para apuntar a esta carpeta ni copies sus archivos automáticamente. La sincronización y la selección de temas se implementarán por separado, con backup y validaciones antes de modificar el directorio activo.

## Privacidad

No guardes aquí archivos `.env`, tokens, claves API ni otros secretos. YASB permite mantener variables privadas en un `.env` local dentro de su directorio activo; ese archivo no debe formar parte del repositorio.

## Referencias oficiales

- [Configuración de YASB v2](https://docs.yasb.dev/v2/configuration)
- [Estilos y Themes Manager de YASB v2](https://docs.yasb.dev/v2/styling)
- [Repositorio comunitario de temas](https://github.com/amnweb/yasb-themes)

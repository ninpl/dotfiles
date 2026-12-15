# Catálogo local de temas YASB v2

Esta carpeta almacena temas propios o temas comunitarios revisados y adaptados para nuestro entorno. Todavía no contiene temas.

## Estructura de cada tema

Crea una carpeta por tema con un identificador legible en minúsculas y kebab-case:

```text
temas/
└── nombre-del-tema/
    ├── config.yaml
    ├── styles.css
    ├── README.md
    └── assets/           (opcional)
```

- `config.yaml`: configuración completa de barras, widgets y comportamiento que necesita el tema.
- `styles.css`: estilos que corresponden a esa configuración.
- `README.md`: descripción, autoría, licencia, requisitos (fuentes, widgets o aplicaciones) y notas de compatibilidad.
- `assets/`: capturas o recursos locales que el tema necesite; es opcional.

Cada paquete es autocontenido. Aunque un tema cambie principalmente los colores, conserva también su `config.yaml` compatible para que el resultado no dependa de modificaciones manuales externas.

## Reglas

1. Mantén los temas compatibles con YASB v2; no mezcles archivos de YASB 3.
2. Comprueba los widgets, fuentes y dependencias declarados por el tema.
3. Conserva la atribución, licencia y enlaces del autor cuando proceda.
4. No incluyas rutas absolutas personales, credenciales ni archivos `.env`.
5. No actives un tema directamente desde esta carpeta. La aplicación trabaja desde su directorio de configuración activo; la futura selección deberá respaldar los archivos actuales antes de sustituirlos.

El formato se inspira en los paquetes de temas comunitarios de YASB, que distribuyen conjuntamente `config.yaml` y `styles.css`. Esta organización local no pretende ser una implementación del Themes Manager ni una fuente que YASB cargue directamente.

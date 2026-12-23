---
name: desarrollo-web
description: Construye o cambia una web o app pequeña. Monta la interfaz, el build, las rutas y el backend mínimo con el stack del proyecto (Vite, React, Tailwind, FastAPI o Node). Úsala cuando diga "haz una web", "añade una página" o "cambia esta vista".
---

# Desarrollo web

## Cuándo usarla

- Hay que crear una página, un panel o una app pequeña.
- Hay que añadir una vista, un formulario o una ruta a un proyecto existente.
- Hay que conectar la interfaz con una API o un backend mínimo.

Ejemplo: "Añade a la app una página /ajustes con un formulario que guarde el nombre en la API."

## Reglas

- Edita los archivos existentes antes de crear nuevos. Respeta el stack y la estructura del proyecto.
- Usa solo librerías que el proyecto ya use. Si falta una, propónla antes de instalarla.
- Haz lo que se pidió: sin paneles de administración, login, base de datos ni analítica si no se pidieron.
- Los secretos van en variables de entorno. Nunca en el código del cliente.
- Valida la entrada en el servidor. No confíes en el navegador.
- Al terminar: un build o typecheck pasa. Para un servidor, arráncalo y muestra la vista previa.
- Si no revisaste la interfaz en el navegador, dilo.

## Pasos

1. **Lee el proyecto.** `package.json` o `pyproject.toml`, estructura, `README`, scripts y estilos globales.
2. **Diseña el mínimo.** Rutas, datos de entrada y salida, estados de carga, vacío y error.
3. **Interfaz.** Componentes pequeños y reutilizables, accesibles (foco, teclado, etiquetas) y con estilos del proyecto.
4. **Datos.** Si hay backend, endpoints claros y validados. Si no, datos de ejemplo en un archivo aparte.
5. **Verifica.** Ejecuta build o typecheck. Arranca el servidor de desarrollo en `0.0.0.0` y abre la vista previa cuando aplique.
6. **Cierra.** Qué archivos cambiaron, cómo se arranca y qué no se pudo comprobar.

## Herramientas de referencia

| Herramienta | Para qué |
|---|---|
| Vite / Next.js | Build y servidor de desarrollo |
| React / Vue / Svelte | Interfaz por componentes |
| Tailwind / shadcn/ui | Estilos y componentes base |
| Tabler Icons / Lucide | Iconos |
| FastAPI / Express / Hono | API mínima |
| Zod / Pydantic | Validación en servidor |
| Playwright | Ver y probar la página |
| `tsc` / `eslint` | Typecheck y lint |

## Salida

Lista de archivos tocados, comando de arranque y puerto de la vista previa. Di si revisaste la página en el navegador o no.

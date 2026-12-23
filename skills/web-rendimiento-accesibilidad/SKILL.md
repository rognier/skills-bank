---
name: web-rendimiento-accesibilidad
description: Analiza una web y propone o construye una versión mejorada. Prioriza rendimiento móvil y accesibilidad. Usa Lighthouse, axe-core y WCAG, además de componentes shadcn/ui, Tailwind, Tabler Icons y Motion. Úsala cuando el usuario diga "analiza mi web y dame una versión mejorada".
---

# Web: rendimiento y accesibilidad

## Cuándo usarla

- El usuario pide analizar o mejorar una web, o crear una versión nueva.
- Hay que priorizar rendimiento móvil y accesibilidad.
- Hay que elegir stack para una landing o un prototipo.

Ejemplo: "Analiza esta landing: pásale Lighthouse en móvil y axe-core, y propón mejoras de accesibilidad."

## Reglas

- Mide antes de opinar. No afirmes mejoras de rendimiento sin datos de Lighthouse antes y después.
- Respeta `prefers-reduced-motion` en toda animación.
- No añadas dependencias que el proyecto no usa. Si el proyecto ya tiene un stack, respétalo.
- Revisa el código y las capturas del repo `landing-demo` antes de proponer cambios.

## Pasos

1. **Lee el proyecto.** Código en `landing-demo` (HTML/CSS o Next), capturas, textos y `LIGHTHOUSE.md` si existe.
2. **Mide.** Ejecuta `GoogleChrome/lighthouse` en móvil. Pasa `dequelabs/axe-core` para accesibilidad. Guarda la salida en `LIGHTHOUSE.md`.
3. **Diagnóstico.** Agrupa problemas en rendimiento (imágenes, fuentes, JS, CSS bloqueante, LCP/CLS/INP), accesibilidad (contraste, foco, etiquetas, navegación por teclado, semántica) y contenido/SEO básico.
4. **Plan.** Lista cambios ordenados por impacto en móvil. Relaciona cada uno con una regla WCAG de `a11yproject/a11yproject.com`.
5. **Implementación.**
   - Componentes accesibles: `shadcn-ui/ui` si es React/Next.
   - Estilos: `tailwindlabs/tailwindcss` si el proyecto ya lo usa o es nuevo.
   - Iconos: `tabler/tabler-icons` (SVG ligeros).
   - Animación: `motiondivision/motion`, siempre con `prefers-reduced-motion`.
   - Prototipo sin build: `twbs/bootstrap`.
   - Presentaciones: `hakimel/reveal.js`.
6. **Verifica.** Vuelve a medir con Lighthouse y axe-core. Compara antes y después.
7. **Entrega.** Resumen de cambios, tabla antes/después y lo que queda pendiente.

## Herramientas de referencia

| Repo | Para qué |
|---|---|
| shadcn-ui/ui | Componentes accesibles de fábrica |
| tailwindlabs/tailwindcss | Estilos que no colisionan al crecer |
| tabler/tabler-icons | Más de 7000 iconos SVG ligeros |
| motiondivision/motion | Animación con `prefers-reduced-motion` |
| GoogleChrome/lighthouse | Auditoría de rendimiento medible |
| dequelabs/axe-core | Accesibilidad automatizada |
| a11yproject/a11yproject.com | WCAG traducido a tareas |
| twbs/bootstrap | Prototipo rápido sin build |
| hakimel/reveal.js | Presentaciones en HTML |

## Salida

Informe con puntuaciones antes/después, lista de cambios por impacto y código o parche si se pide.

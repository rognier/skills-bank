---
name: pruebas-codigo
description: Escribe y ejecuta pruebas mínimas que cubren un cambio. Usa pytest, vitest, Playwright o el runner del proyecto. Úsala cuando pida "añade tests", "comprueba que esto funciona" o al corregir un fallo que necesita una prueba que lo reproduzca.
---

# Pruebas de código

## Cuándo usarla

- El usuario pide tests para un cambio o una función.
- Un bug necesita una prueba que lo reproduzca antes de corregirlo.
- Hay que verificar que un cambio no rompe el comportamiento existente.

Ejemplo: "Añade una prueba con pytest que reproduzca este error de división por cero."

## Reglas

- Sigue el framework y la estructura que ya usa el proyecto. No metas otro runner.
- Una prueba por comportamiento. Nombre que diga qué falla y en qué caso.
- Prueba lo mínimo que cubre la lógica cambiada. No persigas porcentaje de cobertura.
- No uses pruebas contra datos reales ni servicios de pago. Usa dobles o un entorno local.
- No pongas secretos en fixtures ni en salidas.
- Si un test falla, corrige la causa. No lo marques como omitido ni quites aserciones para que pase.

## Pasos

1. **Lee el proyecto.** Muestra el runner real (pytest, vitest, jest, `go test`, Playwright), la configuración y un test de ejemplo.
2. **Define el caso.** Escribe en una línea: entra, acción y salida esperada.
3. **Cubre lo que cambió.** Un camino feliz y los casos límite que importan: vacío, nulo, error, permisos, borde.
4. **Reproduce antes de corregir.** Si es un bug, escribe la prueba y verifica que falla por la razón esperada.
5. **Corrige y repite.** Aplica el arreglo y ejecuta solo esa prueba. Luego la suite del módulo tocado.
6. **Integra.** Añade la prueba a CI solo si el usuario lo pide.
7. **Cierra.** Indica qué se cubrió y qué quedó fuera.

## Herramientas de referencia

| Herramienta | Para qué |
|---|---|
| `pytest` / `vitest` / `jest` | Pruebas unitarias y de integración |
| Playwright | Pruebas de navegador y capturas |
| `coverage` / `c8` | Cubierta, solo como referencia |
| `hypothesis` / `fast-check` | Casos generados y de borde |
| `testcontainers` | Servicios reales en contenedor |
| `curl` / `httpie` | Probar endpoints de forma manual |

## Salida

Lista de pruebas añadidas, el comando para ejecutarlas y el resultado real. Si una prueba falla, dilo con la salida y la causa.

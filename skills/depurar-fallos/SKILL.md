---
name: depurar-fallos
description: Depura un fallo de forma sistemática. Reproduce el error, lee el rastro, aísla la causa, aplica la corrección mínima y verifica con una comprobación. Úsala cuando diga "no funciona", "da error", "arregla este bug" o "por qué falla".
---

# Depurar fallos

## Cuándo usarla

- Un comando, test, build o página falla y la causa no está clara.
- El usuario pide arreglar un bug o entender un comportamiento raro.
- Un cambio rompió algo que antes funcionaba.

Ejemplo: "El test test_login falla solo en CI. Encuentra la causa y arréglalo."

## Reglas

- Primero reproduce el fallo. Si no puedes reproducirlo, dilo.
- Cambia una cosa por vez. No mezcles la corrección con refactor o limpieza.
- Arregla la causa, no el síntoma. No silencies errores ni debilites aserciones para que pase una comprobación.
- No añadas tests ni scripts de prueba para un cambio rutinario, salvo que ayuden a reproducir el fallo o lo pida el usuario.
- Reporta lo que viste: qué comprobaste, qué falló y qué no pudiste probar.

## Pasos

1. **Reproduce.** Anota el comando exacto, la entrada y el error completo. Devuelve el código de salida si usas tuberías.
2. **Lee el rastro.** Muestra las últimas líneas relevantes de log o stack trace. Busca el primer error, no el último aviso.
3. **Aísla.** Reduce el caso: entra el archivo o función mínima, usa `git bisect` si el fallo apareció entre commits, revisa el diff reciente.
4. **Formula una hipótesis.** Escribe qué crees que causa el fallo y cómo comprobarlo con una sola prueba.
5. **Corrige.** Aplica el cambio más pequeño posible. Edita el archivo existente antes de crear uno nuevo.
6. **Verifica.** Ejecuta la comprobación más pequeña que cubra el cambio: un compilador, un typecheck, un build, un test concreto. Si puede fallar en otros casos, prueba el caso límite.
7. **Cierra.** Explica causa, cambio y resultado. Indica qué no pudiste comprobar.

## Herramientas de referencia

| Herramienta | Para qué |
|---|---|
| `git bisect` | Encontrar el commit que introdujo el fallo |
| `gdb` / `pdb` / `debugpy` | Inspeccionar estado en Python o C |
| `node --inspect` / DevTools | Inspeccionar estado en JavaScript |
| `strace` / `ltrace` | Ver llamadas al sistema y librerías |
| `valgrind` | Fugas y errores de memoria |
| `ruff` / `eslint` / `mypy` / `tsc` | Errores estáticos antes de ejecutar |
| Playwright | Reproducir y ver un fallo en la web |

## Salida

Un párrafo con causa y corrección, el comando que reproduce el fallo, el comando que lo verifica y su resultado. Si no se reproduce, indica qué faltó.

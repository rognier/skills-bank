---
name: git-flujo
description: Trabaja con Git y GitHub sin romper el historial. Crea ramas, commits pequeños con mensajes claros, resuelve conflictos, abre PR y revisa diffs antes de publicar. Úsala cuando pida "prepara un commit", "sube esto", "abre un PR" o "hay un conflicto".
---

# Flujo de Git

## Cuándo usarla

- Hay que guardar cambios en Git o subirlos a GitHub.
- Hay un conflicto de fusión o un historial que hay que ordenar.
- Hay que revisar un diff o preparar un PR.

Ejemplo: "Prepara un commit con estos cambios y revisa antes que no haya secretos."

## Reglas

- No hagas `git push`, `reset --hard`, `deploy` ni cambios de producción sin que el usuario lo pida.
- Antes de cada commit: `gitleaks detect --source . -v`. Revisa el diff completo, no archivos sueltos.
- No subas secretos, credenciales, `.env`, claves ni IPs reales.
- No uses `--force` ni reescribas historial compartido. Si se filtró un secreto: rotar la clave primero y luego limpiar con `git filter-repo`.
- Un tema por commit. Mensaje en imperativo, de una línea, con el porqué.
- Usa `git add` por archivo. Evita `git add -A` sin revisar.
- No toques otras ramas, otros chats ni la configuración global de Git.

## Pasos

1. **Estado.** `git status` y `git log --oneline -10` para ver la rama y el estilo de mensajes del repo.
2. **Rama.** Si el cambio no va directo a `main`, crea una rama corta con prefijo: `fix/`, `feat/`, `docs/`.
3. **Revisa.** `git diff` completo. Separa lo pedido de cambios accidentales.
4. **Secreto.** `gitleaks detect --source . -v`. Si hay hallazgo, detente.
5. **Commit.** Añade archivos concretos y escribe el mensaje con el porqué. Incluye el pie de atribución si el proyecto lo pide.
6. **Empuja.** Solo si el usuario lo pidió. Verifica que la rama remota apunta al commit correcto.
7. **PR.** Título corto, resumen de qué cambia y cómo se probó, riesgos y pasos pendientes.
8. **Conflictos.** Reproduce, entiende ambos lados, resuelve manteniendo intención de cada rama, ejecuta el build o test y confirma la resolución.

## Herramientas de referencia

| Herramienta | Para qué |
|---|---|
| `git` | Estado, diff, ramas, bisect, reflog |
| `gh` | PR, issues y releases |
| `gitleaks` | Secretos antes de commit |
| `pre-commit` | Chequeos automáticos antes de commit |
| `git-filter-repo` | Limpiar historial tras un secreto |
| `git-sizer` / `git-squash` | Tamaño del repo y commits |
| `commitlint` / `conventional-commits` | Formato estable de mensajes |
| `git-lfs` | Archivos grandes |

## Salida

Qué archivos entran en el commit, el mensaje usado, el hash y la rama. Si se subió, el enlace. Si algo no se pudo comprobar, dilo.

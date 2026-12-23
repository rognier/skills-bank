---
name: revisar-codigo
description: Revisa un repositorio o un cambio de código. Busca secretos filtrados, CVEs en dependencias e imágenes, patrones de bugs, código duplicado y problemas de estilo. Úsala cuando el usuario diga "revisa este repo", "revisa mi código", "audita la seguridad" o pida una revisión antes de publicar.
---

# Revisar código

## Cuándo usarla

- El usuario pide revisar un repo, una rama, un PR o un conjunto de archivos.
- Antes de hacer público un repo o de desplegar.
- El usuario pide una auditoría de seguridad o de calidad.

Ejemplo: "Revisa este repo antes de hacerlo público y dime si hay secretos o CVEs graves."

## Reglas de seguridad

- Los repos de `rognier` son públicos. Antes de cada commit, ejecuta `gitleaks detect --source . -v`.
- Si encuentras un secreto filtrado: **rota la clave primero**. Luego limpia el historial con `git filter-repo`. Nunca pegues el secreto en el informe.
- No subas ni publiques nada sin que el usuario lo pida.

## Pasos

1. **Identifica el alcance.** Repo, rama, rutas y lenguaje. Lee el README y los archivos de configuración.
2. **Secretos.** Pasa `gitleaks detect` sobre todo el historial. Usa `trufflehog` para confirmar secretos activos y reducir falsos positivos.
3. **Dependencias e imágenes.** Pasa `trivy fs .` y, si hay contenedores, `trivy image <imagen>`.
4. **Patrones de bugs.** Pasa `semgrep` con reglas por lenguaje. En Python, pasa además `ruff check` y `ruff format --check`.
5. **Duplicación.** Pasa `jscpd` si el repo es grande o hay módulos parecidos.
6. **Estilo y automatización.** Recomienda `pre-commit` y `megalinter` si faltan. Recomienda `renovate` si las dependencias están fijadas a mano.
7. **Juicio humano.** Aplica los criterios de `google/eng-practices` (corrección, diseño, complejidad, legibilidad, tests). Usa `awesome-code-review` como checklist.
8. **Informe.** Agrupa por severidad (crítico, alto, medio, bajo). Para cada hallazgo: archivo y línea, qué pasa, por qué importa y cómo se arregla.

## Herramientas de referencia

| Repo | Para qué |
|---|---|
| aquasecurity/trivy | CVEs en dependencias, imágenes y configs |
| gitleaks/gitleaks | Secretos en todo el historial de git |
| trufflesecurity/trufflehog | Secretos verificados en vivo |
| semgrep/semgrep | Patrones de bugs multilenguaje |
| astral-sh/ruff | Linter y formateador Python |
| pre-commit/pre-commit | Chequeos automáticos antes de cada commit |
| oxsecurity/megalinter | 50+ linters en una pasada |
| kucherenko/jscpd | Código duplicado |
| renovatebot/renovate | Actualización automática de dependencias |
| google/eng-practices | Criterios objetivos de revisión |
| joho/awesome-code-review | Checklists de revisión |

## Salida

Un informe en Markdown con: resumen en 3 líneas, tabla de hallazgos por severidad y una lista corta de acciones recomendadas, primero la de secretos.

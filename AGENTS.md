# Reglas para agentes

Repositorio `skills-bank`: skills del asistente y scripts de apoyo. Repo público: no guardes secretos, tokens, claves ni IPs reales.

## Estructura

- `skills/<nombre>/SKILL.md`: una skill. El encabezado YAML simple tiene `name` (igual que la carpeta, minúsculas y guiones) y `description` (máximo 1000 caracteres).
- `_lib/bootstrap.sh`: instala herramientas por perfil.
- `_lib/doctor.sh`: comprueba herramientas y formato de las skills.
- `_lib/install-skills.py`: instala en la cuenta de Freebuff las skills de `skills/*/SKILL.md`.
- `_lib/tests/`: pruebas de `install-skills.py` con servidor local simulado.

## Cómo cambiar una skill

1. Edita el `SKILL.md` existente. Crea una carpeta nueva solo si es una skill nueva.
2. Describe cuándo usarla, reglas, pasos, herramientas y salida esperada. Sin relleno.
3. Actualiza el índice de `README.md` y, si añade herramientas, `_lib/doctor.sh` y `_lib/bootstrap.sh`.
4. No cambies el `name` de una skill existente sin avisar: la cuenta lo usa como clave.

## Comprobaciones antes de terminar

```bash
for f in _lib/*.sh; do bash -n "$f"; done
python3 -m py_compile _lib/install-skills.py
python3 -m unittest discover -s _lib/tests -v
./_lib/bootstrap.sh --perfil todo --dry-run >/dev/null
./_lib/doctor.sh
```

Si tocas ShellCheck o CI, ejecuta también `shellcheck _lib/*.sh` cuando esté instalado.

## Tokens y secretos

- No pidas al usuario que pegue el token en el chat ni lo escribas en archivos.
- `FREEBUFF_TOKEN` está reservado en Freebuff Project settings. El usuario guarda el token como `FB_TOKEN`; el script lo lee de `FREEBUFF_TOKEN`, `FB_TOKEN`, `credentials.json` o el llavero del sistema.
- Prueba siempre `./_lib/install-skills.py --dry-run` antes de instalar en la cuenta.

## Git

- No hagas `push`, `deploy`, `reset --hard` ni cambios de producción sin que el usuario lo pida.
- Antes de commit: `gitleaks detect --source . -v`.
- Un tema por commit. Mensaje en imperativo y en español.

# skills-bank

Skills para el asistente y scripts de apoyo. Punto de entrada: [github.com/rognier/refs](https://github.com/rognier/refs).

Repo público. Nada de secretos, claves, tokens ni IPs reales.

## Estructura

```
skills/
  <nombre>/SKILL.md   skill con encabezado name y description
_lib/
  bootstrap.sh        instala herramientas por perfil
  doctor.sh           comprueba herramientas y formato de las skills
  install-skills.py   instala en tu cuenta las skills de skills/*/SKILL.md
  tests/              pruebas de install-skills.py con servidor simulado
AGENTS.md             reglas del repo para agentes
```

## Índice de skills

| Skill | Cuándo usarla | Qué cubre |
|---|---|---|
| [revisar-codigo](skills/revisar-codigo/SKILL.md) | "revisa este repo", "audita la seguridad" | Secretos (gitleaks, trufflehog), CVEs (trivy), bugs (semgrep, ruff), duplicado (jscpd), dependencias (renovate) |
| [mikrotik-routeros](skills/mikrotik-routeros/SKILL.md) | "revisa mi configuración del MikroTik", cambios de firewall o VPN | RouterOS 7, exports `.rsc` saneados, laboratorio CHR/GNS3, hardening |
| [correo-linux](skills/correo-linux/SKILL.md) | "monta/arregla el correo", TLS o entregabilidad | mailcow, docker-mailserver, Mailu, mail-in-a-box, Stalwart; DNS, DKIM, DMARC, PTR |
| [nube-servidor-linux](skills/nube-servidor-linux/SKILL.md) | "monta/arregla la nube", hardening, backup, TLS | Nextcloud, hardening Linux, certbot/acme.sh, restic, uptime-kuma, S3 |
| [web-rendimiento-accesibilidad](skills/web-rendimiento-accesibilidad/SKILL.md) | "analiza mi web y dame una versión mejorada" | Lighthouse, axe-core, WCAG, shadcn/ui, Tailwind, Motion |
| [video](skills/video/SKILL.md) | "prepara el vídeo para redes", subtítulos, compresión | FFmpeg, auto-editor, whisper.cpp, stable-ts, Remotion, MoviePy, LosslessCut, OBS, Postiz |
| [depurar-fallos](skills/depurar-fallos/SKILL.md) | "no funciona", "da error", "por qué falla" | Reproducir, leer el rastro, `git bisect`, corrección mínima y verificación |
| [pruebas-codigo](skills/pruebas-codigo/SKILL.md) | "añade tests", "comprueba que funciona" | pytest, vitest, Playwright, casos límite, reproducir el bug antes de corregir |
| [git-flujo](skills/git-flujo/SKILL.md) | "prepara un commit", "sube esto", "abre un PR" | Ramas, commits pequeños, `gitleaks`, conflictos, PR, sin `--force` |
| [docker-contenedores](skills/docker-contenedores/SKILL.md) | "monta esto en Docker", "arregla el compose" | Multi-etapa, healthchecks, secretos fuera del repo, `hadolint`, `trivy` |
| [desarrollo-web](skills/desarrollo-web/SKILL.md) | "haz una web", "añade una página" | Interfaz mínima con el stack del proyecto, validación, build y vista previa |

## Uso de `_lib/bootstrap.sh`

Prepara un entorno nuevo. Instala herramientas del sistema y de Python/Go. No instala secretos ni configura cuentas.

```bash
# herramientas base (git, curl, jq, python3)
./_lib/bootstrap.sh

# un perfil concreto
./_lib/bootstrap.sh --perfil revisar-codigo
./_lib/bootstrap.sh --perfil mikrotik
./_lib/bootstrap.sh --perfil correo
./_lib/bootstrap.sh --perfil nube
./_lib/bootstrap.sh --perfil web
./_lib/bootstrap.sh --perfil video
./_lib/bootstrap.sh --perfil depurar
./_lib/bootstrap.sh --perfil pruebas
./_lib/bootstrap.sh --perfil git
./_lib/bootstrap.sh --perfil docker
./_lib/bootstrap.sh --perfil todo

# ver los comandos sin ejecutarlos
./_lib/bootstrap.sh --perfil revisar-codigo --dry-run
```

Perfiles disponibles:

| Perfil | Skill | Qué instala |
|---|---|---|
| `revisar-codigo` | revisar-codigo | gitleaks, trufflehog, trivy, semgrep, ruff, pre-commit |
| `mikrotik` | mikrotik-routeros | ansible, docker |
| `correo` | correo-linux | docker, swaks, dig, openssl |
| `nube` | nube-servidor-linux | docker, restic, certbot |
| `web` | web-rendimiento-accesibilidad y desarrollo-web | node, npx |
| `video` | video | ffmpeg, auto-editor |
| `depurar` | depurar-fallos | gdb, strace, valgrind, ltrace |
| `pruebas` | pruebas-codigo | pytest, npx (vitest, playwright) |
| `git` | git-flujo | gitleaks, pre-commit, gh, git-lfs, git-filter-repo |
| `docker` | docker-contenedores | docker, hadolint, trivy, dive |

Detecta el gestor de paquetes: apt, dnf, pacman o brew. Usa `sudo` si no eres root.

## Uso de `_lib/doctor.sh`

Comprueba que tienes las herramientas y que cada `SKILL.md` tiene `name` y `description`. Devuelve código 1 si falta algo obligatorio.

```bash
./_lib/doctor.sh                  # todo
./_lib/doctor.sh --skill video    # una sola skill
```

## Instalar las skills en tu cuenta

`_lib/install-skills.py` lee `skills/*/SKILL.md`, lo compara con las skills de tu cuenta de Freebuff y envía las nuevas o cambiadas. No borra las skills que no estén en el repo ni cambia su estado o carpeta.

Necesita un token de tu cuenta. Lo busca en este orden:

1. `FREEBUFF_TOKEN` o `FB_TOKEN` en el entorno.
2. El `authToken` de `~/.config/manicode/credentials.json` (o `$FREEBUFF_CONFIG_DIR/credentials.json`).
3. El llavero del sistema, si el archivo dice `"tokenStore": "keychain"`: Windows Credential Manager, Keychain de macOS o libsecret en Linux. La entrada se llama `freebuff-cli/<ruta de credentials.json>`.

**Secretos en Freebuff:** en Settings → Project settings → Secrets, el nombre `FREEBUFF_TOKEN` está reservado y no se puede guardar. Guarda el token como `FB_TOKEN`. El script lo lee y lo usa como `FREEBUFF_TOKEN`. Los secretos guardados llegan a los comandos a partir del mensaje siguiente al guardado.

```bash
./_lib/install-skills.py --dry-run          # ver qué cambiaría
./_lib/install-skills.py                    # instalar todas
./_lib/install-skills.py --skill video      # instalar solo una
```

No guardes el token en el repo ni en el historial de la terminal. Borra cualquier archivo temporal donde hayas copiado el token.

## Pruebas

```bash
python3 -m unittest discover -s _lib/tests -v
```

Las pruebas usan un servidor HTTP local simulado. No tocan tu cuenta ni necesitan token real.

## Aviso de seguridad

Antes de cada commit: `gitleaks detect --source . -v`.
Si se filtra un secreto: rotar la clave primero y luego limpiar el historial con `git filter-repo`.

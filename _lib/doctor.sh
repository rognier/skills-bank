#!/usr/bin/env bash
# doctor.sh — Comprueba que el entorno tiene lo necesario para las skills de skills-bank.
# Uso: ./_lib/doctor.sh [--skill <nombre>]
# Salida: 0 si todo lo obligatorio está, 1 si falta algo obligatorio, 2 si la opción es mala.
# Con --skill solo muestra la sección de esa skill y su SKILL.md.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_DIR="$ROOT/skills"
FILTER=""

while [ $# -gt 0 ]; do
  case "$1" in
    --skill) FILTER="${2:-}"; shift 2 ;;
    -h|--help)
      echo "Uso: $0 [--skill <nombre>]"
      echo "Comprueba herramientas y el formato de las SKILL.md."
      echo "Con --skill solo muestra la sección de esa skill."
      exit 0 ;;
    *) echo "Opción desconocida: $1" >&2; exit 2 ;;
  esac
done

OK=0
MISSING=0
FOUND=0

have() { command -v "$1" >/dev/null 2>&1; }

# check <obligatorio|opcional> <comando> <motivo>
check() {
  local kind="$1" cmd="$2" why="$3"
  if have "$cmd"; then
    printf '  [ok]      %-14s %s\n' "$cmd" "$why"
    OK=$((OK + 1))
  elif [ "$kind" = "obligatorio" ]; then
    printf '  [FALTA]   %-14s %s\n' "$cmd" "$why"
    MISSING=$((MISSING + 1))
  else
    printf '  [opcional] %-13s %s\n' "$cmd" "$why"
  fi
}

# section <clave> <título>: devuelve 1 si --skill pide otra sección.
section() {
  local key="$1" title="$2"
  if [ -n "$FILTER" ] && [ "$FILTER" != "$key" ]; then return 1; fi
  echo
  echo "== $title =="
  return 0
}

if section base "Entorno base"; then
  check obligatorio git      "clonar y versionar"
  check obligatorio bash     "ejecutar los scripts"
  check opcional    jq       "leer JSON en scripts"
  check opcional    python3  "scripts de apoyo"
fi

if section revisar-codigo "revisar-codigo"; then
  check opcional gitleaks    "secretos en el historial de git"
  check opcional trufflehog  "secretos verificados en vivo"
  check opcional trivy       "CVEs en dependencias e imágenes"
  check opcional semgrep     "patrones de bugs"
  check opcional ruff        "linter Python"
  check opcional pre-commit  "chequeos antes de commit"
  check opcional npx         "jscpd y megalinter"
fi

if section mikrotik-routeros "mikrotik-routeros"; then
  check opcional ansible     "configuración repetible"
  check opcional docker      "laboratorio CHR/GNS3"
  check opcional code        "editar .rsc con LSP"
fi

if section correo-linux "correo-linux"; then
  check opcional docker      "compose de correo"
  check opcional swaks       "pruebas SMTP"
  check opcional dig         "consultas DNS (SPF, DKIM, DMARC)"
  check opcional openssl     "revisar TLS"
fi

if section nube-servidor-linux "nube-servidor-linux"; then
  check opcional docker      "servicios autoalojados"
  check opcional restic      "backups cifrados"
  check opcional certbot     "TLS Let's Encrypt"
  check opcional acme.sh     "TLS ACME"
  check opcional ssh         "acceso al servidor"
fi

if section web-rendimiento-accesibilidad "web-rendimiento-accesibilidad"; then
  check opcional node        "build web"
  check opcional npx         "lighthouse y axe-core"
fi

if section video "video"; then
  check opcional ffmpeg      "recorte, 9:16, compresión"
  check opcional ffprobe     "analizar el archivo de entrada"
  check opcional whisper-cli "transcripción local (whisper.cpp)"
  check opcional auto-editor "quitar silencios"
fi

if section depurar-fallos "depurar-fallos"; then
  check opcional gdb         "inspeccionar estado en C y Python"
  check opcional strace      "ver llamadas al sistema"
  check opcional valgrind    "fugas y errores de memoria"
  check opcional ltrace      "ver llamadas a librerías"
  check opcional node        "node --inspect"
fi

if section pruebas-codigo "pruebas-codigo"; then
  check opcional pytest      "pruebas unitarias en Python"
  check opcional npx         "vitest, jest y playwright"
  check opcional playwright  "pruebas de navegador"
  check opcional go          "go test"
fi

if section git-flujo "git-flujo"; then
  check opcional gitleaks    "secretos antes de commit"
  check opcional pre-commit  "chequeos antes de commit"
  check opcional gh          "PR, issues y releases"
  check opcional git-lfs     "archivos grandes"
  check opcional git-filter-repo "limpiar historial tras un secreto"
fi

if section docker-contenedores "docker-contenedores"; then
  check opcional docker      "construir y arrancar contenedores"
  check opcional hadolint    "buenas prácticas en Dockerfile"
  check opcional trivy       "CVEs y secretos en la imagen"
  check opcional dive        "ver capas y tamaño de la imagen"
fi

if section desarrollo-web "desarrollo-web"; then
  check opcional node        "build y servidor de desarrollo"
  check opcional npx         "vite y playwright"
  check opcional tsc         "typecheck"
  check opcional eslint      "lint"
fi

if [ -n "$FILTER" ] && [ ! -d "$SKILLS_DIR/$FILTER" ]; then
  echo "Skill desconocida: $FILTER. Usa el nombre de la carpeta en skills/." >&2
  exit 2
fi

echo
echo "== Skills =="
if [ ! -d "$SKILLS_DIR" ]; then
  echo "  [FALTA] no existe $SKILLS_DIR"
  MISSING=$((MISSING + 1))
else
  for dir in "$SKILLS_DIR"/*/; do
    [ -d "$dir" ] || continue
    name="$(basename "$dir")"
    if [ -n "$FILTER" ] && [ "$name" != "$FILTER" ]; then continue; fi
    FOUND=1
    file="$dir/SKILL.md"
    if [ ! -f "$file" ]; then
      echo "  [FALTA] $name: no tiene SKILL.md"
      MISSING=$((MISSING + 1))
      continue
    fi
    if ! grep -qx -- '---' < <(head -1 "$file"); then
      echo "  [MAL]   $name: SKILL.md no empieza por ---"
      MISSING=$((MISSING + 1))
      continue
    fi
    if ! grep -q '^name:' "$file" || ! grep -q '^description:' "$file"; then
      echo "  [MAL]   $name: falta name o description en el encabezado"
      MISSING=$((MISSING + 1))
      continue
    fi
    printf '  [ok]    %s\n' "$name"
    OK=$((OK + 1))
  done
fi

if [ -n "$FILTER" ] && [ "$FOUND" -ne 1 ]; then
  echo "Skill desconocida: $FILTER. Usa el nombre de la carpeta en skills/." >&2
  exit 2
fi

echo
if [ "$MISSING" -gt 0 ]; then
  echo "Resultado: $OK comprobaciones bien, $MISSING fallos obligatorios."
  echo "Pista: ejecuta ./_lib/bootstrap.sh para instalar lo que falta."
  exit 1
fi
echo "Resultado: $OK comprobaciones bien. Nada obligatorio falta."

#!/usr/bin/env bash
# doctor.sh — Comprueba que el entorno tiene lo necesario para las skills de skills-bank.
# Uso: ./_lib/doctor.sh [--skill <nombre>]
# Salida: 0 si todo lo obligatorio está, 1 si falta algo obligatorio.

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
      exit 0 ;;
    *) echo "Opción desconocida: $1" >&2; exit 2 ;;
  esac
done

OK=0
MISSING=0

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

echo "== Entorno base =="
check obligatorio git      "clonar y versionar"
check obligatorio bash     "ejecutar los scripts"
check opcional    jq       "leer JSON en scripts"
check opcional    python3  "scripts de apoyo"

echo
echo "== revisar-codigo =="
check opcional gitleaks    "secretos en el historial de git"
check opcional trufflehog  "secretos verificados en vivo"
check opcional trivy       "CVEs en dependencias e imágenes"
check opcional semgrep     "patrones de bugs"
check opcional ruff        "linter Python"
check opcional pre-commit  "chequeos antes de commit"
check opcional npx         "jscpd y megalinter"

echo
echo "== mikrotik-routeros =="
check opcional ansible     "configuración repetible"
check opcional docker      "laboratorio CHR/GNS3"
check opcional code        "editar .rsc con LSP"

echo
echo "== correo-linux =="
check opcional docker      "compose de correo"
check opcional swaks       "pruebas SMTP"
check opcional dig         "consultas DNS (SPF, DKIM, DMARC)"
check opcional openssl     "revisar TLS"

echo
echo "== nube-servidor-linux =="
check opcional docker      "servicios autoalojados"
check opcional restic      "backups cifrados"
check opcional certbot     "TLS Let's Encrypt"
check opcional acme.sh     "TLS ACME"
check opcional ssh         "acceso al servidor"

echo
echo "== web-rendimiento-accesibilidad =="
check opcional node        "build web"
check opcional npx         "lighthouse y axe-core"

echo
echo "== video =="
check opcional ffmpeg      "recorte, 9:16, compresión"
check opcional ffprobe     "analizar el archivo de entrada"
check opcional whisper-cli "transcripción local (whisper.cpp)"
check opcional auto-editor "quitar silencios"

echo
echo "== depurar-fallos =="
check opcional gdb         "inspeccionar estado en C y Python"
check opcional strace      "ver llamadas al sistema"
check opcional valgrind    "fugas y errores de memoria"
check opcional ltrace      "ver llamadas a librerías"
check opcional node        "node --inspect"

echo
echo "== pruebas-codigo =="
check opcional pytest      "pruebas unitarias en Python"
check opcional npx         "vitest, jest y playwright"
check opcional playwright  "pruebas de navegador"
check opcional go          "go test"

echo
echo "== git-flujo =="
check opcional gitleaks    "secretos antes de commit"
check opcional pre-commit  "chequeos antes de commit"
check opcional gh          "PR, issues y releases"
check opcional git-lfs     "archivos grandes"
check opcional git-filter-repo "limpiar historial tras un secreto"

echo
echo "== docker-contenedores =="
check opcional docker      "construir y arrancar contenedores"
check opcional hadolint    "buenas prácticas en Dockerfile"
check opcional trivy       "CVEs y secretos en la imagen"
check opcional dive        "ver capas y tamaño de la imagen"

echo
echo "== desarrollo-web =="
check opcional node        "build y servidor de desarrollo"
check opcional npx         "vite y playwright"
check opcional tsc         "typecheck"
check opcional eslint      "lint"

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
    file="$dir/SKILL.md"
    if [ ! -f "$file" ]; then
      echo "  [FALTA] $name: no tiene SKILL.md"
      MISSING=$((MISSING + 1))
      continue
    fi
    if ! head -1 "$file" | grep -qx -- '---'; then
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

echo
if [ "$MISSING" -gt 0 ]; then
  echo "Resultado: $OK comprobaciones bien, $MISSING fallos obligatorios."
  echo "Pista: ejecuta ./_lib/bootstrap.sh para instalar lo que falta."
  exit 1
fi
echo "Resultado: $OK comprobaciones bien. Nada obligatorio falta."

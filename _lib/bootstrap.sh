#!/usr/bin/env bash
# bootstrap.sh — Prepara un entorno nuevo para las skills de skills-bank.
# Instala herramientas base y las de cada perfil de skill.
# Uso: ./_lib/bootstrap.sh [--perfil revisar-codigo|mikrotik|correo|nube|web|video|todo] [--dry-run]
# No instala secretos ni configura cuentas. Solo herramientas del sistema.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PERFIL="base"
DRY=0

while [ $# -gt 0 ]; do
  case "$1" in
    --perfil) PERFIL="${2:-}"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    -h|--help)
      cat <<'EOF'
Uso: ./_lib/bootstrap.sh [--perfil <nombre>] [--dry-run]

Perfiles:
  base             git, curl, jq, python3 (por defecto)
  revisar-codigo   gitleaks, trufflehog, trivy, semgrep, ruff, pre-commit
  mikrotik         ansible
  correo           docker, swaks, dnsutils, openssl
  nube             docker, restic, certbot
  web              node, npx
  video            ffmpeg, auto-editor
  todo             todos los perfiles
  --dry-run        Muestra los comandos sin ejecutarlos
EOF
      exit 0 ;;
    *) echo "Opción desconocida: $1" >&2; exit 2 ;;
  esac
done

have() { command -v "$1" >/dev/null 2>&1; }

# run <descripción> <comando...>
run() {
  local desc="$1"; shift
  if [ "$DRY" -eq 1 ]; then
    echo "[dry-run] $desc: $*"
  else
    echo "== $desc =="
    "$@"
  fi
}

detect_pm() {
  if [ -f /etc/debian_version ]; then
    echo "apt"
  elif [ -f /etc/fedora-release ] || [ -f /etc/redhat-release ]; then
    echo "dnf"
  elif [ -f /etc/arch-release ]; then
    echo "pacman"
  elif have brew; then
    echo "brew"
  else
    echo "desconocido"
  fi
}

PM="$(detect_pm)"
SUDO=""
if [ "$PM" != "brew" ] && [ "$(id -u)" -ne 0 ]; then
  if have sudo; then SUDO="sudo"; fi
fi

install_pkg() {
  local pkg="$1"
  case "$PM" in
    apt)    run "apt install $pkg" $SUDO apt-get install -y "$pkg" ;;
    dnf)    run "dnf install $pkg" $SUDO dnf install -y "$pkg" ;;
    pacman) run "pacman -S $pkg" $SUDO pacman -S --noconfirm "$pkg" ;;
    brew)   run "brew install $pkg" brew install "$pkg" ;;
    *)      echo "No conozco el gestor de paquetes. Instala a mano: $pkg" ;;
  esac
}

ensure_base() {
  echo "== Base ($PM) =="
  for tool in git curl python3; do
    have "$tool" && continue
    case "$PM" in
      apt|dnf|pacman|brew) install_pkg "$tool" ;;
      *) echo "Falta $tool. Instálalo a mano." ;;
    esac
  done
  if ! have jq; then
    case "$PM" in
      apt|dnf|pacman|brew) install_pkg jq ;;
      *) echo "Falta jq. Instálalo a mano." ;;
    esac
  fi
}

ensure_go_tool() {
  local bin="$1" pkg="$2"
  if have "$bin"; then return; fi
  if ! have go; then
    echo "Falta $bin y falta go. Instala go o el binario a mano ($pkg)."
    return
  fi
  run "go install $pkg" go install "$pkg"
  echo "Añade \$(go env GOPATH)/bin a PATH si no está."
}

ensure_pipx_tool() {
  local bin="$1" pkg="$2"
  if have "$bin"; then return; fi
  if have pipx; then
    run "pipx install $pkg" pipx install "$pkg"
  elif have pip3; then
    run "pip3 install --user $pkg" pip3 install --user "$pkg"
  else
    echo "Falta $bin y no hay pipx ni pip3. Instálalo a mano ($pkg)."
  fi
}

perfil_revisar_codigo() {
  # Herramientas por binario; las de Go y Python se instalan sin root.
  if ! have gitleaks; then
    if have brew; then install_pkg gitleaks
    else echo "Falta gitleaks. Instálalo a mano: https://github.com/gitleaks/gitleaks/releases"; fi
  fi
  ensure_go_tool trufflehog "github.com/trufflesecurity/trufflehog/v3@latest"
  if ! have trivy; then
    if have brew; then install_pkg trivy
    else echo "Falta trivy. Instálalo a mano: https://github.com/aquasecurity/trivy/releases"; fi
  fi
  ensure_pipx_tool semgrep semgrep
  ensure_pipx_tool ruff ruff
  ensure_pipx_tool pre-commit pre-commit
  if ! have npx; then
    echo "Falta npx (jscpd, megalinter). Instala node o usa docker."
  fi
}

perfil_mikrotik() {
  ensure_pipx_tool ansible ansible-core
  if ! have docker; then
    case "$PM" in
      apt) install_pkg docker.io ;;
      dnf|pacman|brew) install_pkg docker ;;
      *) echo "Falta docker para el laboratorio CHR/GNS3." ;;
    esac
  fi
  echo "Recuerda: prueba en CHR/GNS3 y usa exports saneados."
}

perfil_correo() {
  if ! have docker; then
    case "$PM" in
      apt) install_pkg docker.io ;;
      dnf|pacman|brew) install_pkg docker ;;
      *) echo "Falta docker." ;;
    esac
  fi
  if ! have swaks; then
    case "$PM" in
      apt|dnf|brew) install_pkg swaks ;;
      *) echo "Falta swaks. Instálalo a mano." ;;
    esac
  fi
  if ! have dig; then
    case "$PM" in
      apt) install_pkg dnsutils ;;
      dnf) install_pkg bind-utils ;;
      pacman|brew) install_pkg bind ;;
      *) echo "Falta dig." ;;
    esac
  fi
  have openssl || install_pkg openssl
}

perfil_nube() {
  if ! have docker; then
    case "$PM" in
      apt) install_pkg docker.io ;;
      dnf|pacman|brew) install_pkg docker ;;
    esac
  fi
  if ! have restic; then
    case "$PM" in
      apt|dnf|pacman|brew) install_pkg restic ;;
      *) echo "Falta restic. Instálalo a mano." ;;
    esac
  fi
  if ! have certbot; then
    if have brew; then install_pkg certbot
    else echo "Falta certbot. Instálalo con el gestor de paquetes o acme.sh."; fi
  fi
}

perfil_web() {
  if ! have node; then
    echo "Falta node. Instala Node 20+ y luego: npx playwright --version (opcional)."
  else
    echo "Node OK: $(node --version)"
  fi
}

perfil_video() {
  if ! have ffmpeg; then
    case "$PM" in
      apt|dnf|pacman|brew) install_pkg ffmpeg ;;
      *) echo "Falta ffmpeg. Instálalo a mano." ;;
    esac
  fi
  if ! have auto-editor; then
    ensure_pipx_tool auto-editor auto-editor
  fi
  echo "whisper.cpp: clónalo y compílalo desde https://github.com/ggml-org/whisper.cpp"
}

case "$PERFIL" in
  base) ensure_base ;;
  revisar-codigo) ensure_base; perfil_revisar_codigo ;;
  mikrotik) ensure_base; perfil_mikrotik ;;
  correo) ensure_base; perfil_correo ;;
  nube) ensure_base; perfil_nube ;;
  web) ensure_base; perfil_web ;;
  video) ensure_base; perfil_video ;;
  todo)
    ensure_base
    perfil_revisar_codigo
    perfil_mikrotik
    perfil_correo
    perfil_nube
    perfil_web
    perfil_video
    ;;
  *) echo "Perfil desconocido: $PERFIL. Usa --help." >&2; exit 2 ;;
esac

echo
echo "Listo. Siguiente paso: ./_lib/doctor.sh"
echo "Skills en: $ROOT/skills"

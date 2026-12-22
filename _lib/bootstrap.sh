#!/usr/bin/env bash
# bootstrap.sh — Prepara un entorno nuevo para las skills de skills-bank.
# Instala herramientas base y las de cada perfil de skill.
# Uso: ./_lib/bootstrap.sh [--perfil revisar-codigo|mikrotik|correo|nube|web|video|depurar|pruebas|git|docker|todo] [--dry-run]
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
  video            ffmpeg, auto-editor
  depurar          gdb, strace, valgrind, ltrace
  pruebas          pytest, npx (vitest, playwright)
  git              gitleaks, pre-commit, gh, git-lfs, git-filter-repo
  docker           docker, hadolint, trivy, dive
  web              node, npx (web-rendimiento-accesibilidad y desarrollo-web)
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

ensure_linux_tool() {
  local bin="$1" pkg="$2"
  if have "$bin"; then return; fi
  case "$PM" in
    apt|dnf|pacman) install_pkg "$pkg" ;;
    *) echo "Falta $bin. Instálalo a mano ($pkg)." ;;
  esac
}

ensure_docker() {
  have docker && return 0
  case "$PM" in
    apt) install_pkg docker.io ;;
    dnf|pacman|brew) install_pkg docker ;;
    *) echo "Falta docker." ;;
  esac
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
  # Sirve para web-rendimiento-accesibilidad y para desarrollo-web.
  if ! have node; then
    echo "Falta node. Instala Node 20+ y luego: npx playwright --version (opcional)."
  else
    echo "Node OK: $(node --version)"
  fi
  if ! have npx; then
    echo "Falta npx. Se instala con node."
  else
    echo "Opcional: npx playwright install chromium para ver la página."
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

perfil_depurar() {
  ensure_linux_tool gdb gdb
  ensure_linux_tool strace strace
  ensure_linux_tool valgrind valgrind
  ensure_linux_tool ltrace ltrace
  echo "Opcional: pdb viene con Python, node --inspect con Node y Playwright con el perfil web."
}

perfil_pruebas() {
  ensure_pipx_tool pytest pytest
  if ! have npx; then
    echo "Falta npx (vitest, jest, playwright). Instala node o usa el perfil web."
  else
    echo "Opcional: npx playwright install chromium para pruebas de navegador."
  fi
}

perfil_git() {
  if ! have gitleaks; then
    if have brew; then install_pkg gitleaks
    else echo "Falta gitleaks. Instálalo a mano: https://github.com/gitleaks/gitleaks/releases"; fi
  fi
  ensure_pipx_tool pre-commit pre-commit
  ensure_pipx_tool git-filter-repo git-filter-repo
  if ! have gh; then
    case "$PM" in
      apt|dnf|brew) install_pkg gh ;;
      pacman) install_pkg github-cli ;;
      *) echo "Falta gh. Instálalo a mano: https://cli.github.com" ;;
    esac
  fi
  ensure_linux_tool git-lfs git-lfs
  if ! have git-lfs && have brew; then install_pkg git-lfs; fi
}

perfil_docker() {
  ensure_docker
  if ! have hadolint; then
    if have brew; then install_pkg hadolint
    else echo "Falta hadolint. Instálalo a mano: https://github.com/hadolint/hadolint/releases"; fi
  fi
  if ! have trivy; then
    if have brew; then install_pkg trivy
    else echo "Falta trivy. Instálalo a mano: https://github.com/aquasecurity/trivy/releases"; fi
  fi
  if ! have dive; then
    if have brew; then install_pkg dive
    else echo "Falta dive. Instálalo a mano: https://github.com/wagoodman/dive/releases"; fi
  fi
}

case "$PERFIL" in
  base) ensure_base ;;
  revisar-codigo) ensure_base; perfil_revisar_codigo ;;
  mikrotik) ensure_base; perfil_mikrotik ;;
  correo) ensure_base; perfil_correo ;;
  nube) ensure_base; perfil_nube ;;
  web) ensure_base; perfil_web ;;
  video) ensure_base; perfil_video ;;
  depurar) ensure_base; perfil_depurar ;;
  pruebas) ensure_base; perfil_pruebas ;;
  git) ensure_base; perfil_git ;;
  docker) ensure_base; perfil_docker ;;
  todo)
    ensure_base
    perfil_revisar_codigo
    perfil_mikrotik
    perfil_correo
    perfil_nube
    perfil_web
    perfil_video
    perfil_depurar
    perfil_pruebas
    perfil_git
    perfil_docker
    ;;
  *) echo "Perfil desconocido: $PERFIL. Usa --help." >&2; exit 2 ;;
esac

echo
echo "Listo. Siguiente paso: ./_lib/doctor.sh"
echo "Skills en: $ROOT/skills"

#!/usr/bin/env python3
"""install-skills.py — Instala en la cuenta las skills de skills/*/SKILL.md.

Uso: ./_lib/install-skills.py [--skill <nombre>]... [--dry-run] [--base-url <url>]

Lee cada SKILL.md, lo compara con las skills que ya hay en la cuenta y envía
las nuevas o cambiadas. No borra las skills de la cuenta que no estén en el repo
ni cambia su estado (enabled) o su carpeta.

Token: variable FREEBUFF_TOKEN o FB_TOKEN, el authToken del perfil "default"
de ~/.config/manicode/credentials.json (o $FREEBUFF_CONFIG_DIR/credentials.json)
si la CLI de Freebuff tiene la sesión en el archivo, o el llavero del sistema
(Windows Credential Manager, Keychain de macOS, libsecret en Linux) cuando la
CLI guarda ahí la sesión con tokenStore "keychain".

Salida: 0 si todo está bien, 1 si hay error, 2 si la opción es mala.
"""

import argparse
import base64
import json
import os
import re
import subprocess
import sys
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILLS_DIR = ROOT / "skills"
API_PATH = "/api/v1/cloud/skills?includeEnabled=1"
DEFAULT_BASE_URL = "https://www.codebuff.com"

NAME_RE = re.compile(r"^[a-z0-9][a-z0-9-]{0,63}$")
MAX_DESCRIPTION = 1000
MAX_INSTRUCTIONS = 50000


def fail(message, code=1):
    print(message, file=sys.stderr)
    raise SystemExit(code)


def parse_frontmatter(text, path):
    """Lee name y description de un SKILL.md con frontmatter YAML simple."""
    text = text.lstrip("\ufeff").replace("\r\n", "\n")
    if not text.startswith("---\n"):
        fail(f"{path}: no empieza por ---")
    end = text.find("\n---", 4)
    if end == -1:
        fail(f"{path}: falta el cierre --- del encabezado")
    header = text[4:end]
    body = text[end + 4 :]
    if body.startswith("\n"):
        body = body[1:]
    meta = {}
    for line in header.splitlines():
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        if ":" not in line:
            fail(f"{path}: línea de encabezado no válida: {line!r}")
        key, value = line.split(":", 1)
        key = key.strip()
        value = value.strip()
        if value.startswith('"') and value.endswith('"'):
            try:
                value = json.loads(value)
            except json.JSONDecodeError:
                fail(f"{path}: valor entre comillas no válido en {key}")
        elif value.startswith("'") and value.endswith("'"):
            value = value[1:-1].replace("''", "'")
        meta[key] = value
    return meta, body.strip()


def load_local_skills(selected):
    if not SKILLS_DIR.is_dir():
        fail(f"No existe {SKILLS_DIR}")
    skills = []
    for path in sorted(SKILLS_DIR.glob("*/SKILL.md")):
        folder = path.parent.name
        meta, body = parse_frontmatter(path.read_text(encoding="utf-8"), path)
        name = meta.get("name", "")
        description = meta.get("description", "")
        if name != folder:
            fail(f"{path}: name ({name!r}) no coincide con la carpeta ({folder!r})")
        if not NAME_RE.match(name):
            fail(f"{path}: nombre de skill no válido: {name!r}")
        if not description:
            fail(f"{path}: falta description")
        if len(description) > MAX_DESCRIPTION:
            fail(f"{path}: description pasa de {MAX_DESCRIPTION} caracteres")
        if not body:
            fail(f"{path}: no tiene instrucciones después del encabezado")
        if len(body) > MAX_INSTRUCTIONS:
            fail(f"{path}: las instrucciones pasan de {MAX_INSTRUCTIONS} caracteres")
        skills.append({
            "name": name,
            "description": description,
            "instructions": body,
        })
    if selected:
        known = {s["name"] for s in skills}
        unknown = [name for name in selected if name not in known]
        if unknown:
            fail("Skill desconocida: " + ", ".join(unknown)
                 + ". Usa el nombre de la carpeta en skills/.", 2)
        skills = [s for s in skills if s["name"] in set(selected)]
    return skills


def read_windows_keychain(target):
    """Lee una credencial genérica de Windows Credential Manager."""
    import ctypes
    from ctypes import wintypes

    class FILETIME(ctypes.Structure):
        _fields_ = [("dwLowDateTime", wintypes.DWORD),
                    ("dwHighDateTime", wintypes.DWORD)]

    class CREDENTIALW(ctypes.Structure):
        _fields_ = [
            ("Flags", wintypes.DWORD),
            ("Type", wintypes.DWORD),
            ("TargetName", wintypes.LPWSTR),
            ("Comment", wintypes.LPWSTR),
            ("LastWritten", FILETIME),
            ("CredentialBlobSize", wintypes.DWORD),
            ("CredentialBlob", ctypes.POINTER(ctypes.c_char)),
            ("Persist", wintypes.DWORD),
            ("AttributeCount", wintypes.DWORD),
            ("Attributes", ctypes.c_void_p),
            ("TargetAlias", wintypes.LPWSTR),
            ("UserName", wintypes.LPWSTR),
        ]

    advapi32 = ctypes.WinDLL("advapi32", use_last_error=True)
    cred_read = advapi32.CredReadW
    cred_read.argtypes = [wintypes.LPCWSTR, wintypes.DWORD, wintypes.DWORD,
                          ctypes.POINTER(ctypes.POINTER(CREDENTIALW))]
    cred_read.restype = wintypes.BOOL
    cred_free = advapi32.CredFree
    cred_free.argtypes = [ctypes.c_void_p]
    cred_free.restype = None

    pointer = ctypes.POINTER(CREDENTIALW)()
    CRED_TYPE_GENERIC = 1
    if not cred_read(target, CRED_TYPE_GENERIC, 0, ctypes.byref(pointer)):
        return None
    try:
        cred = pointer.contents
        blob = ctypes.string_at(cred.CredentialBlob, cred.CredentialBlobSize)
        return blob.decode("utf-8", "replace").strip() or None
    finally:
        cred_free(pointer)


def run_secret_command(command):
    try:
        result = subprocess.run(command, capture_output=True, text=True,
                                timeout=8, check=False)
    except (OSError, subprocess.SubprocessError):
        return None
    if result.returncode != 0:
        return None
    return result.stdout.strip() or None


def read_keychain_token(credentials):
    """Lee el token que la CLI de Freebuff guarda en el llavero del sistema."""
    path = str(credentials)
    if sys.platform == "win32":
        return read_windows_keychain("freebuff-cli/" + path)
    if sys.platform == "darwin":
        return run_secret_command([
            "security", "find-generic-password",
            "-s", "freebuff-cli", "-a", path, "-w",
        ])
    if sys.platform.startswith("linux"):
        token = run_secret_command([
            "secret-tool", "lookup", "service", "freebuff-cli", "name", path,
        ])
        if token:
            return token
        return run_secret_command([
            "secret-tool", "lookup", "service", "freebuff-cli", "username", path,
        ])
    return None


def get_token():
    for variable in ("FREEBUFF_TOKEN", "FB_TOKEN"):
        env_token = os.environ.get(variable, "").strip()
        if env_token:
            return env_token
    config_dir = os.environ.get("FREEBUFF_CONFIG_DIR")
    base = Path(config_dir) if config_dir else Path.home() / ".config" / "manicode"
    credentials = base / "credentials.json"
    if credentials.is_file():
        try:
            data = json.loads(credentials.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            data = {}
        profile = data.get("default") if isinstance(data, dict) else None
        if isinstance(profile, dict):
            token = profile.get("authToken")
            if isinstance(token, str) and token.strip():
                return token.strip()
            if profile.get("tokenStore") == "keychain":
                token = read_keychain_token(credentials)
                if token:
                    return token
                fail(
                    "La sesión de Freebuff CLI está en el llavero del sistema y este "
                    "script no pudo leerla.\n"
                    "Exporta FREEBUFF_TOKEN o FB_TOKEN con el token de la cuenta y "
                    "vuelve a intentarlo."
                )
    fail(
        "No hay token de Freebuff.\n"
        "Exporta FREEBUFF_TOKEN o FB_TOKEN o inicia sesión con la CLI de Freebuff."
    )


def api_request(url, token, method="GET", payload=None):
    data = None
    if payload is not None:
        data = json.dumps(payload, ensure_ascii=False).encode("utf-8")
    request = urllib.request.Request(
        url,
        data=data,
        method=method,
        headers={
            "Authorization": "Bearer " + token,
            "Accept": "application/json",
            "Content-Type": "application/json",
        },
    )
    try:
        with urllib.request.urlopen(request, timeout=20) as response:
            raw = response.read()
            body = json.loads(raw) if raw else None
            return response.status, body
    except urllib.error.HTTPError as error:
        raw = error.read()
        message = ""
        try:
            parsed = json.loads(raw)
            if isinstance(parsed, dict):
                message = str(parsed.get("error") or parsed.get("message") or "")
        except (ValueError, UnicodeDecodeError):
            message = raw[:200].decode("utf-8", "replace")
        return error.code, {"error": message}
    except urllib.error.URLError as error:
        fail(f"No se pudo conectar con {url}: {error.reason}")


def get_snapshot(url, token):
    status, body = api_request(url, token)
    if status in (401, 403):
        detail = body.get("error", "") if isinstance(body, dict) else ""
        fail(
            f"La cuenta rechazó el token (HTTP {status})."
            + (f" {detail}" if detail else "")
            + "\nRevisa FREEBUFF_TOKEN o vuelve a iniciar sesión con la CLI de Freebuff."
        )
    if status != 200 or not isinstance(body, dict):
        detail = body.get("error", "") if isinstance(body, dict) else ""
        fail(f"Error al leer las skills de la cuenta (HTTP {status}). {detail}".strip())
    revision = body.get("revision")
    settings = body.get("settings")
    skills = settings.get("skills") if isinstance(settings, dict) else None
    if not isinstance(revision, int) or not isinstance(skills, list):
        fail("La respuesta de la cuenta no tiene el formato esperado.")
    return revision, skills


def merge_skills(remote_skills, local_skills):
    by_name = {entry.get("name"): entry for entry in remote_skills
               if isinstance(entry, dict)}
    merged = list(remote_skills)
    changes = []
    positions = {entry.get("name"): index for index, entry in enumerate(merged)}
    for local in local_skills:
        name = local["name"]
        old = by_name.get(name)
        entry = {
            "name": name,
            "description": local["description"],
            "instructions": local["instructions"],
        }
        if isinstance(old, dict):
            if "enabled" in old:
                entry["enabled"] = old["enabled"]
            if "folder" in old:
                entry["folder"] = old["folder"]
            same = (
                old.get("name") == entry["name"]
                and old.get("description") == entry["description"]
                and old.get("instructions") == entry["instructions"]
                and old.get("enabled") == entry.get("enabled")
                and old.get("folder") == entry.get("folder")
                and not old.get("files")
            )
            if same:
                changes.append(("sin cambios", name))
                continue
            merged[positions[name]] = entry
            changes.append(("actualizado", name))
        else:
            positions[name] = len(merged)
            merged.append(entry)
            changes.append(("nuevo", name))
    return merged, changes


def print_changes(changes):
    for state, name in changes:
        print(f"  [{state}] {name}")


def main():
    parser = argparse.ArgumentParser(
        description="Instala en tu cuenta de Freebuff las skills de skills/*/SKILL.md.",
    )
    parser.add_argument("--skill", action="append", metavar="NOMBRE",
                        help="instala solo esta skill (repetible)")
    parser.add_argument("--dry-run", action="store_true",
                        help="muestra los cambios sin enviarlos a la cuenta")
    parser.add_argument("--base-url", default=os.environ.get("FREEBUFF_API_URL", DEFAULT_BASE_URL),
                        help="URL de la API (por defecto %(default)s)")
    args = parser.parse_args()

    base_url = args.base_url.rstrip("/")
    url = base_url + API_PATH
    local_skills = load_local_skills(args.skill or [])
    if not local_skills:
        fail("No hay skills en skills/*/SKILL.md")
    token = get_token()

    for attempt in range(3):
        if attempt > 0:
            print(f"Reintento {attempt + 1}...")
        revision, remote_skills = get_snapshot(url, token)
        merged, changes = merge_skills(remote_skills, local_skills)
        print_changes(changes)
        pending = [name for state, name in changes if state != "sin cambios"]
        if not pending:
            print("La cuenta ya tiene estas skills al día.")
            return
        if args.dry_run:
            print(f"Dry-run: {len(pending)} skill(s) se instalarían. No se envió nada.")
            return
        snapshot = {"revision": revision, "settings": {"skills": merged}}
        encoded = base64.b64encode(
            json.dumps(snapshot, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
        ).decode("ascii")
        status, body = api_request(
            url, token, method="PUT",
            payload={"encoding": "base64", "data": encoded},
        )
        if status == 409:
            continue
        if status in (401, 403):
            detail = body.get("error", "") if isinstance(body, dict) else ""
            fail(f"La cuenta rechazó el token (HTTP {status}). {detail}".strip())
        if status not in (200, 204):
            detail = body.get("error", "") if isinstance(body, dict) else ""
            fail(f"Error al guardar las skills (HTTP {status}). {detail}".strip())
        print(f"Listo: {len(pending)} skill(s) instaladas en la cuenta.")
        return
    fail("La cuenta cambió mientras se guardaba (conflicto de revisión). Vuelve a intentarlo.")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Pruebas de install-skills.py con un servidor HTTP local simulado."""

import base64
import importlib.util
import json
import os
import subprocess
import sys
import tempfile
import threading
import unittest
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = ROOT / "_lib" / "install-skills.py"
API_PATH = "/api/v1/cloud/skills?includeEnabled=1"


def load_module():
    spec = importlib.util.spec_from_file_location("install_skills", SCRIPT)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


class FakeAccount:
    """Estado de una cuenta simulada: revisión y skills."""

    def __init__(self, token="dummy-token-for-tests", skills=None, reject_token=False):
        self.token = token
        self.revision = 1
        self.skills = list(skills or [])
        self.reject_token = reject_token
        self.puts = []
        self.gets = 0


def make_handler(account):
    class Handler(BaseHTTPRequestHandler):
        def log_message(self, *args):
            pass

        def _send(self, status, body):
            raw = json.dumps(body).encode("utf-8")
            self.send_response(status)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(raw)))
            self.end_headers()
            self.wfile.write(raw)

        def _authorized(self):
            return (
                not account.reject_token
                and self.headers.get("Authorization") == "Bearer " + account.token
            )

        def do_GET(self):
            if self.path != API_PATH:
                self._send(404, {"error": "not found"})
                return
            if not self._authorized():
                self._send(401, {"error": "Sign in to Freebuff to use Cloud"})
                return
            account.gets += 1
            self._send(200, {
                "revision": account.revision,
                "settings": {"skills": account.skills},
            })

        def do_PUT(self):
            if self.path != API_PATH:
                self._send(404, {"error": "not found"})
                return
            if not self._authorized():
                self._send(401, {"error": "Sign in to Freebuff to use Cloud"})
                return
            length = int(self.headers.get("Content-Length", "0"))
            payload = json.loads(self.rfile.read(length))
            snapshot = json.loads(base64.b64decode(payload["data"]))
            account.puts.append(snapshot)
            account.revision += 1
            account.skills = snapshot["settings"]["skills"]
            self._send(200, {"revision": account.revision})

    return Handler


class ServerCase(unittest.TestCase):
    account = None

    def start_server(self, account):
        self.account = account
        server = ThreadingHTTPServer(("127.0.0.1", 0), make_handler(account))
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        self.addCleanup(server.shutdown)
        self.addCleanup(server.server_close)
        return f"http://127.0.0.1:{server.server_address[1]}"

    def run_script(self, *args, env_extra=None):
        env = {key: value for key, value in os.environ.items()
               if key not in ("FREEBUFF_TOKEN", "FB_TOKEN", "FREEBUFF_CONFIG_DIR")}
        env["FREEBUFF_CONFIG_DIR"] = str(Path(tempfile.gettempdir()) / "no-such-freebuff-config")
        if env_extra:
            env.update(env_extra)
        return subprocess.run(
            [sys.executable, str(SCRIPT), *args],
            capture_output=True, text=True, env=env, timeout=30,
        )


class UnitTests(unittest.TestCase):
    def setUp(self):
        self.module = load_module()

    def test_parse_frontmatter_quoted_description(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "SKILL.md"
            path.write_text(
                '---\nname: demo\ndescription: "Usa \\"comillas\\" aquí"\n---\n\nCuerpo.\n',
                encoding="utf-8",
            )
            meta, body = self.module.parse_frontmatter(
                path.read_text(encoding="utf-8"), path
            )
        self.assertEqual(meta["name"], "demo")
        self.assertEqual(meta["description"], 'Usa "comillas" aquí')
        self.assertEqual(body, "Cuerpo.")

    def test_merge_preserves_enabled_and_folder(self):
        remote = [
            {"name": "demo", "description": "vieja", "instructions": "viejo",
             "enabled": False, "folder": "mis-skills"},
            {"name": "otra", "description": "x", "instructions": "y"},
        ]
        local = [{"name": "demo", "description": "nueva", "instructions": "nuevo"}]
        merged, changes = self.module.merge_skills(remote, local)
        self.assertEqual(changes, [("actualizado", "demo")])
        self.assertEqual(len(merged), 2)
        self.assertEqual(merged[0]["description"], "nueva")
        self.assertFalse(merged[0]["enabled"])
        self.assertEqual(merged[0]["folder"], "mis-skills")
        self.assertEqual(merged[1]["name"], "otra")

    def test_merge_reports_unchanged_and_new(self):
        remote = [{"name": "demo", "description": "d", "instructions": "i"}]
        local = [
            {"name": "demo", "description": "d", "instructions": "i"},
            {"name": "nueva", "description": "nd", "instructions": "ni"},
        ]
        merged, changes = self.module.merge_skills(remote, local)
        self.assertEqual(changes, [("sin cambios", "demo"), ("nuevo", "nueva")])
        self.assertEqual([s["name"] for s in merged], ["demo", "nueva"])

    def test_token_prefers_fb_token_when_freebuff_token_absent(self):
        env = dict(os.environ)
        old = {key: env.pop(key, None)
               for key in ("FREEBUFF_TOKEN", "FB_TOKEN", "FREEBUFF_CONFIG_DIR")}
        try:
            os.environ["FB_TOKEN"] = "valor-de-prueba"
            os.environ["FREEBUFF_CONFIG_DIR"] = tempfile.gettempdir()
            self.assertEqual(self.module.get_token(), "valor-de-prueba")
        finally:
            for key in ("FREEBUFF_TOKEN", "FB_TOKEN", "FREEBUFF_CONFIG_DIR"):
                os.environ.pop(key, None)
            for key, value in old.items():
                if value is not None:
                    os.environ[key] = value


class DryRunTests(ServerCase):
    def test_dry_run_with_fb_token_does_not_send_put(self):
        account = FakeAccount()
        url = self.start_server(account)
        result = self.run_script(
            "--skill", "video", "--dry-run", "--base-url", url,
            env_extra={"FB_TOKEN": account.token},
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("[nuevo] video", result.stdout)
        self.assertIn("No se envió nada", result.stdout)
        self.assertEqual(account.gets, 1)
        self.assertEqual(account.puts, [])

    def test_bad_token_exits_with_message(self):
        account = FakeAccount(reject_token=True)
        url = self.start_server(account)
        result = self.run_script(
            "--skill", "video", "--dry-run", "--base-url", url,
            env_extra={"FREEBUFF_TOKEN": account.token},
        )
        self.assertEqual(result.returncode, 1)
        self.assertIn("HTTP 401", result.stderr)
        self.assertEqual(account.puts, [])

    def test_keychain_pointer_without_store_exits_cleanly(self):
        with tempfile.TemporaryDirectory() as tmp:
            config = Path(tmp) / "manicode"
            config.mkdir()
            (config / "credentials.json").write_text(
                json.dumps({"default": {"tokenStore": "keychain"}}),
                encoding="utf-8",
            )
            result = self.run_script(
                "--skill", "video", "--dry-run", "--base-url", "http://127.0.0.1:9",
                env_extra={"FREEBUFF_CONFIG_DIR": str(config)},
            )
        self.assertEqual(result.returncode, 1)
        self.assertIn("llavero", result.stderr)


class InstallTests(ServerCase):
    def test_install_updates_existing_skill_and_preserves_account_fields(self):
        account = FakeAccount(skills=[
            {"name": "video", "description": "vieja", "instructions": "viejo",
             "enabled": False, "folder": "personal"},
            {"name": "ajena", "description": "x", "instructions": "y"},
        ])
        url = self.start_server(account)
        result = self.run_script(
            "--skill", "video", "--base-url", url,
            env_extra={"FREEBUFF_TOKEN": account.token},
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("Listo: 1 skill(s) instaladas", result.stdout)
        self.assertEqual(len(account.puts), 1)
        installed = account.puts[0]["settings"]["skills"]
        by_name = {item["name"]: item for item in installed}
        self.assertIn("ajena", by_name)
        local = {s["name"]: s for s in load_module().load_local_skills([])}
        self.assertEqual(by_name["video"]["description"],
                         local["video"]["description"])
        self.assertEqual(by_name["video"]["instructions"],
                         local["video"]["instructions"])
        self.assertFalse(by_name["video"]["enabled"])
        self.assertEqual(by_name["video"]["folder"], "personal")


class SkillFormatTests(unittest.TestCase):
    def test_all_local_skills_load(self):
        module = load_module()
        skills = module.load_local_skills([])
        self.assertEqual(len(skills), 11)
        for skill in skills:
            self.assertLessEqual(len(skill["description"]), module.MAX_DESCRIPTION)
            self.assertTrue(skill["instructions"])


if __name__ == "__main__":
    unittest.main()

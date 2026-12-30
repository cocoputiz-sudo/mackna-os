#!/usr/bin/env python3
"""Le a chave do ambiente APT_CHAVE, mesmo com quebras de linha perdidas, e a importa no GnuPG. Nunca mostra o conteudo."""
import base64, os, re, subprocess, sys
t = os.environ.get("APT_CHAVE", "")
if not t.strip(): sys.exit("Falta o segredo APT_CHAVE")
ini, fim = "BEGIN PGP PRIVATE KEY BLOCK" in t, "END PGP PRIVATE KEY BLOCK" in t
m = re.search(r"BEGIN PGP PRIVATE KEY BLOCK-*(.*?)-*END PGP PRIVATE KEY BLOCK", t, re.S)
corpo = re.sub(r"\s+", "", m.group(1) if m else re.sub(r"-+(BEGIN|END)[A-Z ]*-*", "", t))
corpo = re.sub(r"=[A-Za-z0-9+/]{4}$", "", corpo)  # soma de verificacao do PGP
try: dados = base64.b64decode(corpo + "=" * (-len(corpo) % 4), validate=True)
except Exception: dados = b""
ok = dados and subprocess.run(["gpg", "--batch", "-q", "--import"], input=dados, stderr=subprocess.DEVNULL).returncode == 0
if not ok: sys.exit(f"APT_CHAVE nao e uma chave valida: inicio={'sim' if ini else 'nao'}, fim={'sim' if fim else 'nao'}, tamanho={len(t)}")

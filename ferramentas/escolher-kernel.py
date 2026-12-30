#!/usr/bin/env python3
"""Escolhe a versao do kernel: fica na serie atual enquanto ela tem suporte; depois vai para a estavel mais nova."""
import json, re, sys, urllib.request, pathlib
arq = pathlib.Path(__file__).resolve().parent.parent / "kernel" / "serie"
serie = arq.read_text().strip()
d = json.load(open(sys.argv[1])) if len(sys.argv) > 1 else json.load(urllib.request.urlopen("https://www.kernel.org/releases.json", timeout=60))
rs = [r for r in d["releases"] if r["moniker"] in ("stable", "longterm", "mainline") and re.fullmatch(r"\d+\.\d+(\.\d+)?", r["version"])]
num = lambda v: tuple(map(int, v.split(".")))
da_serie = [r for r in rs if ".".join(r["version"].split(".")[:2]) == serie]
vivos = [r for r in da_serie if not r["iseol"]]
if vivos: v = max((r["version"] for r in vivos), key=num)
else:
    novos = [r["version"] for r in rs if r["moniker"] == "stable" and not r["iseol"] and num(r["version"])[:2] > num(serie)]
    v = max(novos, key=num) if novos else (da_serie[0]["version"] if da_serie else "")
if not v: sys.exit("nenhuma versao adequada")
print(v, v if v.count(".") == 2 else v + ".0", ".".join(v.split(".")[:2]))

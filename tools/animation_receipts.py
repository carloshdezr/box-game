"""Anota las operaciones e IDs de Open Cloud sin volver a crear assets al reanudar."""
import csv
import os
from pathlib import Path
import re
import sys
import hashlib
import json
import time

path = Path(__file__).resolve().parents[1] / "docs" / "LOTE_ANIMACIONES.csv"


def save(name, operation, asset_id="", display=""):
    if not re.fullmatch(r"[a-zA-Z0-9_-]+", operation):
        raise ValueError(operation)
    if asset_id and not re.fullmatch(r"[1-9][0-9]+", asset_id):
        raise ValueError(asset_id)
    with path.open(encoding="utf8", newline="") as src:
        reader = csv.DictReader(src)
        rows = list(reader)
        fields = reader.fieldnames[:3] + ["operacion", "assetId", "nombre"]
    row, = [r for r in rows if r["archivo"] == name + ".rbxm"]
    if row.get("assetId") and row["assetId"] != asset_id:
        raise ValueError("El archivo ya tiene ID")
    if row.get("operacion") and row["operacion"] != operation:
        raise ValueError("Resolver primero la operación anterior")
    row.update(operacion=operation, assetId=asset_id, nombre=display or name)
    tmp = path.with_suffix(".csv.tmp")
    with tmp.open("w", encoding="utf8", newline="") as dst:
        writer = csv.DictWriter(dst, fieldnames=fields, lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)
        dst.flush()
        os.fsync(dst.fileno())
    os.replace(tmp, path)


def upload(sid, call, args):
    if args != ["--approved-5033842342"]:
        raise ValueError("Se requiere aprobación del lote de zToT1x")
    directory = path.parents[1] / "tools/cuerpo/rbxm"
    with path.open(encoding="utf8", newline="") as src:
        rows = list(csv.DictReader(src))
    assert len(rows) == 196 and len({r["archivo"] for r in rows}) == 196
    assert any(r["archivo"] == "Box_Jab_Flaco.rbxm" and r["assetId"] == "125856188654705" for r in rows)
    check = call("execute_luau", dict(studio_id=sid, datamodel_type="Edit",
        code='return game.CreatorId==5033842342 and game:GetService("StudioService"):GetUserId()==5033842342'))
    if check[0].get("text") != "true":
        raise ValueError(check)

    def invoke(method, endpoint, **kwargs):
        for delay in (0, 10, 30, 60):
            time.sleep(delay)
            result = call("open_cloud_invoke", dict(studio_id=sid, method=method,
                          endpoint=endpoint, scopes=["asset:write"], **kwargs))
            text = result[0].get("text", str(result))
            if "-> 429" in text:
                print("Límite, esperando", flush=True)
                continue
            if "-> 200" in text:
                return json.loads(text[text.index("{"):])
            raise RuntimeError(text[:320])
        raise RuntimeError("429")

    for i, row in enumerate(rows, 1):
        if row["assetId"]:
            continue
        file = row["archivo"]
        assert re.fullmatch(r"Box_[A-Za-z0-9]+_[A-Za-z]+\.rbxm", file)
        source = directory / file
        assert hashlib.sha256(source.read_bytes()).hexdigest() == row["sha256"]
        name = source.stem
        op = row["operacion"]
        try:
            if not op:
                req = dict(assetType="Animation", displayName=name, description="Box V1",
                           creationContext={"creator": {"userId": "5033842342"}})
                result = invoke("POST", "/assets/v1/assets", bodyEncoding="multipart",
                                body=json.dumps({"request": json.dumps(req)}),
                                files=[dict(name="fileContent", path=source.as_posix(), contentType="model/x-rbxm")])
                op = result["operationId"]
                save(name, op)
            for wait in (.5, 1, 2, 4, 8):
                time.sleep(wait)
                result = invoke("GET", "/assets/v1/operations/" + op)
                if result.get("done"):
                    break
            if not result.get("response"):
                print("Pendiente", name, op, str(result.get("error"))[:160], flush=True)
                continue
            asset = result["response"]
            save(name, op, asset["assetId"], asset["displayName"])
            print(i, name, asset["assetId"], asset.get("moderationResult"), flush=True)
            if asset["creationContext"]["creator"]["userId"] != "5033842342":
                raise ValueError("Propietario inesperado")
        except RuntimeError as err:
            print(name, err, flush=True)
            if "-> 400" not in str(err):
                raise


def integrate():
    """No modifica Boxer.lua si falta alguna operación o se repitió un destino."""
    with path.open(encoding="utf8", newline="") as src:
        rows = list(csv.DictReader(src))
    slots = {}
    ids = set()
    for row in rows:
        asset = row.get("assetId", "")
        if not re.fullmatch(r"[1-9][0-9]*", asset) or asset in ids or not row["operacion"]:
            raise ValueError("Revisar " + row["archivo"])
        ids.add(asset)
        for target in row["destinos en Config/Boxer.lua"].split():
            name, level = re.fullmatch(r"AnimationIds\.(\w+)\[([1-5])\]", target).groups()
            if not row["archivo"].startswith("Box_" + name + "_"):
                raise ValueError(target)
            group = slots.setdefault(name, [None] * 5)
            if group[int(level)-1]:
                raise ValueError(target)
            group[int(level)-1] = asset
    if len(ids) != 196 or len(slots) != 48 or not all(all(v) for v in slots.values()):
        raise ValueError("Lote incompleto")
    boxer = path.parents[1] / "src/ReplicatedStorage/Config/Boxer.lua"
    source = boxer.read_text(encoding="utf8")
    start = source.index("\tAnimationIds = {")
    end = source.index("\n}", start)
    lines = ["\tAnimationIds = {", "\t\t-- Flaco, Atlético, Marcado, Musculoso, Bestia. Ver docs/LOTE_ANIMACIONES.csv."]
    for name, group in sorted(slots.items()):
        lines.append("\t\t" + name + " = { " + ", ".join(group) + " },")
    lines.append("\t},")
    boxer.write_text(source[:start] + "\n".join(lines) + source[end:], encoding="utf8")


if __name__ == "__main__":
    if sys.argv[1:] == ["integrate"]:
        integrate()
    else:
        save(*sys.argv[1:])

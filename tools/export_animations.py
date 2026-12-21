"""Exportación local. Nunca llama a la API de publicación."""
import base64
import csv
import hashlib
import json
import pathlib
import re


def manifest(dest, names):
    """Comprueba las cinco versiones y prepara una sola solicitud por movimiento distinto."""
    csv_path = dest.parents[2] / "docs" / "LOTE_ANIMACIONES.csv"
    if csv_path.exists() and "operacion" in csv_path.read_text(encoding="utf8").splitlines()[0]:
        raise ValueError("Ya hay un registro de publicación. No sobrescribir el lote.")
    queue = []
    for name in names:
        rows = json.loads((dest / (name + ".json")).read_text(encoding="utf8"))
        if [r["level"] for r in rows] != [1, 2, 3, 4, 5]:
            raise ValueError(name)
        for row in rows:
            file = row["file"]
            if row["clip"] != name or not re.fullmatch("Box_" + name + r"_[a-zA-Z]+\.rbxm", file):
                raise ValueError(file)
            data = (dest / file).read_bytes()
            if hashlib.sha256(data).hexdigest() != row["sha256"] or len(data) > 20_000_000:
                raise ValueError(file)
            if file != row["upload"]:
                continue
            levels = [str(r["level"]) for r in rows if r["upload"] == file]
            request = dict(assetType="Animation", displayName=file[:-5],
                           description="Box V1 - " + name,
                           creationContext={"creator": {"userId": "5033842342"}})
            queue.append(dict(file=file, levels=levels, sha256=row["sha256"], request=request))
    if sum(len(job["levels"]) for job in queue) != 5 * len(names):
        raise ValueError("Faltan destinos")
    (dest / "lote.json").write_text(json.dumps(queue, indent=2), encoding="utf8")
    with (dest.parents[2] / "docs" / "LOTE_ANIMACIONES.csv").open("w", newline="", encoding="utf8") as out:
        writer = csv.writer(out, lineterminator="\n")
        writer.writerow(["archivo", "destinos en Config/Boxer.lua", "sha256"])
        for job in queue:
            clip = job["file"].split("_")[1]
            slots = " ".join(f"AnimationIds.{clip}[{i}]" for i in job["levels"])
            writer.writerow([job["file"], slots, job["sha256"]])
    print(len(queue), "solicitudes locales. Ninguna enviada.")


def export(sid, call, selected):
    def edit(code):
        result = call("execute_luau", dict(studio_id=sid, datamodel_type="Edit",
                                          code=code, timeout=100))
        return result[0]["text"]

    root = pathlib.Path(__file__).resolve().parent
    dest = root / "cuerpo" / "rbxm"
    dest.mkdir(exist_ok=True)
    script = (root / "export_animation.luau").read_text(encoding="utf8")
    names = edit('return table.concat(require(game.ServerStorage.RevisionModulos.BoxerKeyframes).Names,",")').split(",")
    if not all(re.fullmatch("[A-Za-z0-9_]+", name) for name in names):
        raise ValueError(names)
    for name in selected or names:
        if name not in names:
            raise ValueError(name)
        size = int(edit('local name = "' + name + '"\n' + script))
        raw = "".join(edit(f"return _G.BodyCheck.exportData:sub({i+1},{i+80000})")
                      for i in range(0, size, 80000))
        if len(raw) != size:
            raise RuntimeError("Transferencia incompleta: " + name)
        rows = json.loads(raw)
        if len(rows) != 5:
            raise ValueError(name)
        for row in rows:
            data = base64.b64decode(row.pop("binary"), validate=True)
            if not data.startswith(b"<roblox!") or len(data) != row["bytes"]:
                raise ValueError(name)
            row["sha256"] = hashlib.sha256(data).hexdigest()
            (dest / row["file"]).write_bytes(data)
        (dest / (name + ".json")).write_text(json.dumps(rows, indent=2), encoding="utf8")
        print(name, len(set(r["upload"] for r in rows)), flush=True)
    if not selected:
        manifest(dest, names)

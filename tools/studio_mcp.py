# Llama herramientas del MCP de Roblox Studio desde la terminal y guarda capturas en archivo.
# Solo para pruebas y capturas de documentación (no cambia el juego).
# Uso:
#   python tools/studio_mcp.py luau <Edit|Server|Client> archivo.lua      -> imprime el resultado
#   python tools/studio_mcp.py shot salida.jpg [cx cy cz lx ly lz]         -> guarda la captura
#   python tools/studio_mcp.py call <herramienta> args.json
import base64, glob, json, os, subprocess, sys, threading, queue

EXE = sorted(glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\StudioMCP.exe")), key=os.path.getmtime)[-1]
proc = subprocess.Popen([EXE], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
lines = queue.Queue()
threading.Thread(target=lambda: [lines.put(l) for l in proc.stdout], daemon=True).start()
counter = [0]

def rpc(method, params=None, notify=False, timeout=150):
    msg = {"jsonrpc": "2.0", "method": method}
    if params is not None:
        msg["params"] = params
    if not notify:
        counter[0] += 1
        msg["id"] = counter[0]
    proc.stdin.write((json.dumps(msg) + "\n").encode())
    proc.stdin.flush()
    if notify:
        return None
    while True:
        reply = json.loads(lines.get(timeout=timeout))
        if reply.get("id") == counter[0]:
            return reply

def studio():
    text = call("list_roblox_studios", {})[0].get("text", "{}")
    for s in json.loads(text).get("studios", []):
        if s.get("placeId") == 111090309292395:
            return s["id"]
    raise SystemExit("No está abierto el lugar de pruebas 111090309292395")

def call(name, args):
    reply = rpc("tools/call", {"name": name, "arguments": args})
    result = reply.get("result") or reply
    return result.get("content", [result]) if isinstance(result, dict) else [result]

rpc("initialize", {"protocolVersion": "2024-11-05", "capabilities": {}, "clientInfo": {"name": "box-tools", "version": "1"}})
rpc("notifications/initialized", notify=True)
try:
    cmd = sys.argv[1]
    if cmd == "upload-animations":
        from animation_receipts import upload
        upload(studio(), call, sys.argv[2:])
    elif cmd == "export-animations":
        from export_animations import export
        export(studio(), call, sys.argv[2:])
    elif cmd == "luau":
        code = open(sys.argv[3], encoding="utf-8").read()
        for c in call("execute_luau", {"studio_id": studio(), "datamodel_type": sys.argv[2], "code": code}):
            print(c.get("text", c))
    elif cmd == "shot":
        args = {"studio_id": studio(), "capture_id": "Doc", "datamodel_type": os.environ.get("SHOT_DM", "Client")}
        if len(sys.argv) >= 9:
            v = [float(x) for x in sys.argv[3:9]]
            args["camera_position"], args["look_at_position"] = v[:3], v[3:]
        saved = False
        for c in call("screen_capture", args):
            if c.get("type") == "image":
                open(sys.argv[2], "wb").write(base64.b64decode(c["data"]))
                saved = True
            else:
                print(c.get("text", c))
        print("guardada" if saved else "sin imagen", sys.argv[2])
    else:
        args = json.loads(open(sys.argv[3], encoding="utf-8").read()) if len(sys.argv) > 3 else {}
        args.setdefault("studio_id", studio())
        for c in call(cmd, args):
            print(c.get("text", c) if c.get("type") != "image" else "[imagen]")
finally:
    proc.kill()

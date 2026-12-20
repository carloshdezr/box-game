# Blender: arte del pase de temporada «Furia Esmeralda» (2026-12-19). Sin IA: todo sale de modelos del juego y piezas
# hechas aquí con buena luz.
#   banner     → fondo de ring con luces verdes + el personaje del juego en guardia, guantes verde jade y rayos verdes.
#   monedas_1..3 → montoncitos de la moneda de estrella (la única del juego) para las recompensas de monedas.
#   mision_*   → íconos de misiones: boxeador esquivando, ring, cinturón, costal y guante.
# El personaje se arma con las mallas y texturas reales del juego en la pose exacta de Studio:
#   pose.json / esquive.json = CFrame y tamaño de cada pieza (los saca un script en Studio con CosmeticFigure),
#   mesh/<id>.obj y tex/<id>.png = mallas y texturas bajadas con tools/candidatoA/dumpmesh.py y dump.py.
# Uso: blender -b --factory-startup --python pase_blender.py -- <carpeta con pose.json, mesh/, tex/> <salida> [solo]
import bpy, sys, os, json, math, random, re
from mathutils import Vector, Matrix

args = sys.argv[sys.argv.index("--") + 1:]
SRC, OUT = args[0], args[1]
ONLY = set(args[2].split(",")) if len(args) > 2 else None
os.makedirs(OUT, exist_ok=True)
HERE = os.path.dirname(os.path.abspath(__file__))
GLOVES = os.path.normpath(os.path.join(HERE, "..", "lowpoly", "exportar", "guantes"))

def lin(c):
    c = c / 255
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
def rgb(r, g, b, a=1): return (lin(r), lin(g), lin(b), a)
JADE = rgb(0, 178, 110)
GREEN = rgb(60, 255, 140)

def reset(w, h, transparent=True):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    eng = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in eng else "BLENDER_EEVEE"
    sc.render.resolution_x, sc.render.resolution_y = w, h
    sc.render.film_transparent = transparent
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA" if transparent else "RGB"
    sc.view_settings.view_transform = "Standard"
    world = bpy.data.worlds.new("w"); sc.world = world; world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.05, 0.07, 0.07, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.6
    return sc

def glow(sc, strength=0.9, size=7):
    """Brillo (Glare) en el compositor para neón, rayos y focos."""
    try:
        tree = bpy.data.node_groups.new("comp", "CompositorNodeTree")
        sc.compositing_node_group = tree
        inp = tree.nodes.new("CompositorNodeRLayers")
        g = tree.nodes.new("CompositorNodeGlare")
        for key, val in (("Type", "Bloom"), ("Quality", "High"), ("Threshold", 0.75), ("Strength", strength), ("Size", size / 9)):
            if key in g.inputs:
                try: g.inputs[key].default_value = val
                except Exception: pass
        try: g.glare_type = "BLOOM"
        except Exception: pass
        out = tree.nodes.new("NodeGroupOutput")
        tree.interface.new_socket("Image", in_out="OUTPUT", socket_type="NodeSocketColor")
        tree.links.new(inp.outputs["Image"], g.inputs["Image"])
        tree.links.new(g.outputs["Image"], out.inputs[0])
    except Exception as e:
        print("sin glare:", e)

def mat(name, color, metal=0.0, rough=0.5, emit=None, strength=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = color
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    if emit:
        b.inputs["Emission Color"].default_value = emit
        b.inputs["Emission Strength"].default_value = strength
    return m

def area(sc, name, loc, energy, size, col, aim):
    l = bpy.data.lights.new(name, "AREA"); l.energy = energy; l.size = size; l.color = col[:3]
    o = bpy.data.objects.new(name, l); sc.collection.objects.link(o); o.location = loc
    o.rotation_euler = (Vector(aim) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    return o

def camera(sc, loc, aim, lens=50, ortho=None):
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
    cam.data.lens = lens
    if ortho: cam.data.type = "ORTHO"; cam.data.ortho_scale = ortho
    cam.location = loc
    cam.rotation_euler = (Vector(aim) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    return cam

def render(sc, name):
    sc.render.filepath = os.path.join(OUT, name + ".png")
    bpy.ops.render.render(write_still=True)
    print("render", name)

def want(name): return ONLY is None or name in ONLY

# ---------------------------------------------------------------- personaje del juego (pose de Studio)
P = Matrix(((-1, 0, 0), (0, 0, 1), (0, 1, 0)))  # Roblox (Y arriba, mira a -Z) → Blender (Z arriba, mira a -Y, hacia la cámara)
def obj(path):
    vs, ts, fs = [], [], []
    for line in open(path):
        p = line.split()
        if not p: continue
        if p[0] == "v": vs.append(Vector(tuple(float(x) for x in p[1:4])))
        elif p[0] == "vt": ts.append((float(p[1]), float(p[2])))
        elif p[0] == "f": fs.append([tuple(int(i) - 1 for i in q.split("/")) for q in p[1:]])
    return vs, ts, fs

def glove_material(color=None, glowing=True):
    color = color or JADE
    m = bpy.data.materials.new("guante"); m.use_nodes = True
    nt = m.node_tree; N, L = nt.nodes, nt.links
    b = N["Principled BSDF"]
    tex = N.new("ShaderNodeTexImage"); tex.image = bpy.data.images.load(os.path.join(SRC, "tex", "78855791105674.png"))
    mix = N.new("ShaderNodeMix"); mix.data_type = "RGBA"; mix.inputs[6].default_value = (1, 1, 1, 1); mix.inputs[7].default_value = color
    L.new(tex.outputs["Alpha"], mix.inputs[0])
    mul = N.new("ShaderNodeMix"); mul.data_type = "RGBA"; mul.blend_type = "MULTIPLY"; mul.inputs[0].default_value = 1
    L.new(tex.outputs["Color"], mul.inputs[6]); L.new(mix.outputs[2], mul.inputs[7])
    L.new(mul.outputs[2], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.32
    b.inputs["Emission Color"].default_value = GREEN
    # Brillo verde solo donde va el color (la máscara), no en el puño blanco.
    em = N.new("ShaderNodeMath"); em.operation = "MULTIPLY"; em.inputs[1].default_value = 0.45 if glowing else 0.0
    L.new(tex.outputs["Alpha"], em.inputs[0]); L.new(em.outputs[0], b.inputs["Emission Strength"])
    try: b.inputs["Coat Weight"].default_value = 0.5; b.inputs["Coat Roughness"].default_value = 0.15
    except Exception: pass
    return m

def character(sc, posefile, offset=Vector((0, 0, 0)), glove=None, glowing=True):
    pose = json.load(open(os.path.join(SRC, posefile)))
    gmat = glove_material(glove, glowing)
    objs = []
    for part in pose:
        if part["name"].startswith("Hombro"): continue
        c = part["cf"]
        R = Matrix(((c[3], c[4], c[5]), (c[6], c[7], c[8]), (c[9], c[10], c[11])))
        t = P @ Vector((c[0], c[1], c[2]))
        Rb = P @ R @ P.transposed()
        size = Vector(part["size"])
        m = re.search(r"(\d+)$", part["mesh"] or "")
        if m and os.path.exists(os.path.join(SRC, "mesh", m.group(1) + ".obj")):
            vs, ts, fs = obj(os.path.join(SRC, "mesh", m.group(1) + ".obj"))
            lo = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
            hi = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
            ctr, ext = (lo + hi) / 2, hi - lo
            scale = Vector((size.x / max(ext.x, 1e-5), size.y / max(ext.y, 1e-5), size.z / max(ext.z, 1e-5)))
            world = [t + Rb @ (P @ Vector(((v.x - ctr.x) * scale.x, (v.y - ctr.y) * scale.y, (v.z - ctr.z) * scale.z))) + offset for v in vs]
            me = bpy.data.meshes.new(part["name"]); me.from_pydata(world, [], [[a for a, _ in f] for f in fs])
            if ts:
                uv = me.uv_layers.new(name="UV")
                for poly, f in zip(me.polygons, fs):
                    for li, (_, ti) in zip(poly.loop_indices, f): uv.data[li].uv = ts[ti]
            for poly in me.polygons: poly.use_smooth = True
            ob = bpy.data.objects.new(part["name"], me); sc.collection.objects.link(ob)
            if "Glove" in part["name"]:
                me.materials.append(gmat)
            else:
                tm = re.search(r"(\d+)$", part["tex"] or "")
                col = [x / 255 for x in part["color"]]
                mm = bpy.data.materials.new(part["name"]); mm.use_nodes = True
                b = mm.node_tree.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = 0.7
                if tm and os.path.exists(os.path.join(SRC, "tex", tm.group(1) + ".png")):
                    tx = mm.node_tree.nodes.new("ShaderNodeTexImage"); tx.image = bpy.data.images.load(os.path.join(SRC, "tex", tm.group(1) + ".png"))
                    mm.node_tree.links.new(tx.outputs["Color"], b.inputs["Base Color"])
                else:
                    b.inputs["Base Color"].default_value = (lin(part["color"][0]), lin(part["color"][1]), lin(part["color"][2]), 1)
                me.materials.append(mm)
            objs.append(ob)
        elif part["name"] in ("Cinturon", "Placa"):
            bpy.ops.mesh.primitive_cylinder_add(vertices=40, radius=0.5, depth=1) if part["name"] == "Cinturon" else bpy.ops.mesh.primitive_cube_add(size=1)
            ob = bpy.context.active_object
            if part["name"] == "Cinturon":
                ob.scale = (size.x, size.z, size.y)
                ob.matrix_world = Matrix.Translation(t + offset) @ Rb.to_4x4() @ Matrix.Diagonal((size.x, size.z, size.y, 1))
            else:
                ob.matrix_world = Matrix.Translation(t + offset) @ Rb.to_4x4() @ Matrix.Diagonal((size.x, size.z, size.y, 1))
            ob.data.materials.append(mat(part["name"], rgb(*part["color"]), 0.3 if part["name"] == "Placa" else 0, 0.45))
            objs.append(ob)
    return objs

def bounds(objs):
    lo = Vector((1e9, 1e9, 1e9)); hi = -lo
    for o in objs:
        for v in o.data.vertices:
            w = o.matrix_world @ v.co
            lo = Vector((min(lo.x, w.x), min(lo.y, w.y), min(lo.z, w.z))); hi = Vector((max(hi.x, w.x), max(hi.y, w.y), max(hi.z, w.z)))
    return lo, hi

def bolt(sc, start, end, segments, jitter, thick, material, seed, branches=2):
    random.seed(seed)
    def line(a, b, n, j, th):
        pts = [a + (b - a) * (i / n) + (Vector((random.uniform(-j, j), random.uniform(-j, j) * 0.4, random.uniform(-j, j))) if 0 < i < n else Vector()) for i in range(n + 1)]
        cu = bpy.data.curves.new("rayo", "CURVE"); cu.dimensions = "3D"; cu.bevel_depth = th; cu.bevel_resolution = 1
        sp = cu.splines.new("POLY"); sp.points.add(len(pts) - 1)
        for i, p in enumerate(pts): sp.points[i].co = (p.x, p.y, p.z, 1); sp.points[i].radius = 1 - 0.7 * i / len(pts)
        ob = bpy.data.objects.new("rayo", cu); sc.collection.objects.link(ob); cu.materials.append(material)
        return pts
    pts = line(start, end, segments, jitter, thick)
    for _ in range(branches):
        k = random.randint(1, segments - 1)
        d = (end - start).normalized()
        tip = pts[k] + (d + Vector((random.uniform(-1, 1), random.uniform(-.3, .3), random.uniform(-1, 1)))).normalized() * (end - start).length * 0.35
        line(pts[k], tip, 4, jitter * 0.6, thick * 0.6)

# ---------------------------------------------------------------- banner (v2, 2026-12-19)
# Franja 2.5:1 con el personaje de la cintura para arriba, un poco de lado y en guardia de golpe. En Roblox va al
# centro-derecha del banner y sus bordes se funden con el fondo verde oscuro (UIGradient), así sirve en PC y celular.
BANNER_BG = rgb(6, 22, 16)
def make_banner(posefile, name, yaw):
    # 2026-12-19 v3: banner ancho 6:1 como el de objetivo-pase.png; el personaje queda a la derecha (≈65 % del ancho)
    # y la mitad izquierda oscura y libre para el título (sin rayos ni focos de ese lado).
    sc = reset(1800, 300, transparent=False)
    sc.world.node_tree.nodes["Background"].inputs[0].default_value = BANNER_BG
    sc.world.node_tree.nodes["Background"].inputs[1].default_value = 1
    deep = rgb(0, 150, 84)  # jade más oscuro: con luz encima no se deslava
    body = character(sc, posefile, glove=deep, glowing=True)
    for m in bpy.data.materials:
        if m.name.startswith("guante"):
            for n in m.node_tree.nodes:
                if n.type == "MATH": n.inputs[1].default_value = 0.22
    lo, hi = bounds(body); mid = (lo + hi) / 2
    pivot = bpy.data.objects.new("pivote", None); sc.collection.objects.link(pivot); pivot.location = (mid.x, mid.y, 0)
    for o in body:
        mw = o.matrix_world.copy(); o.parent = pivot; o.matrix_parent_inverse = pivot.matrix_world.inverted(); o.matrix_world = mw
    pivot.rotation_euler = (0, 0, math.radians(yaw))
    bpy.context.view_layer.update()
    lo, hi = bounds(body); mid = (lo + hi) / 2
    top = hi.z + 0.6
    bottom = top - 3.8  # de la cintura para arriba
    H = top - bottom
    # Fondo: lona, cuerdas tenues, postes, gradas y focos verdes arriba.
    ropes = [mat("r", rgb(120, 20, 28), 0, .45), mat("w", rgb(150, 150, 155), 0, .45), mat("b", rgb(20, 50, 130), 0, .45)]
    for i, h in enumerate((1.4, 2.6, 3.8)):
        bpy.ops.mesh.primitive_cylinder_add(radius=0.07, depth=60, location=(0, mid.y + 7, lo.z + h), rotation=(0, math.pi / 2, 0))
        bpy.context.active_object.data.materials.append(ropes[2 - i])
    post = mat("poste", rgb(60, 66, 76), 1, 0.3)
    for x in (-7, 7):
        bpy.ops.mesh.primitive_cylinder_add(radius=0.22, depth=5, location=(mid.x + x, mid.y + 7, lo.z + 2.5)); bpy.context.active_object.data.materials.append(post)
    stands = mat("gradas", rgb(8, 16, 13), 0, 0.9)
    for row in range(5):
        bpy.ops.mesh.primitive_cube_add(size=1, location=(mid.x, mid.y + 13 + row * 1.5, lo.z + 0.8 + row * 1.0)); o = bpy.context.active_object
        o.scale = (60, 1.3, 1.0); o.data.materials.append(stands)
    lamp = mat("foco", (1, 1, 1, 1), 0, .3, rgb(150, 255, 190), 25)
    for i, x in enumerate((4, 6.5, 9, 11.5)):
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.28, location=(mid.x + x, mid.y + 16, top + 2.4 + (i % 2) * 0.4)); bpy.context.active_object.data.materials.append(lamp)
    # Halo verde detrás (radial) para separar la silueta.
    # Neblina aditiva (emisión + transparente): no tapa las cuerdas ni deja orillas en el banner ancho.
    haze = bpy.data.materials.new("neblina"); haze.use_nodes = True
    nt = haze.node_tree; nt.nodes.clear()
    outn = nt.nodes.new("ShaderNodeOutputMaterial"); em = nt.nodes.new("ShaderNodeEmission"); tr = nt.nodes.new("ShaderNodeBsdfTransparent")
    add = nt.nodes.new("ShaderNodeAddShader"); em.inputs["Color"].default_value = rgb(20, 170, 90)
    nt.links.new(em.outputs[0], add.inputs[0]); nt.links.new(tr.outputs[0], add.inputs[1]); nt.links.new(add.outputs[0], outn.inputs["Surface"])
    try: haze.surface_render_method = "BLENDED"
    except Exception: pass
    k = 4
    bpy.ops.mesh.primitive_plane_add(size=1, location=(mid.x, mid.y + 6, (top + bottom) / 2), rotation=(math.pi / 2, 0, 0)); o = bpy.context.active_object
    o.scale = (H * 2.6 * k, H * 3.0, 1); o.data.materials.append(haze)
    tc = nt.nodes.new("ShaderNodeTexCoord"); gr = nt.nodes.new("ShaderNodeTexGradient"); gr.gradient_type = "SPHERICAL"
    mp = nt.nodes.new("ShaderNodeMapping"); mp.inputs["Scale"].default_value = (2.0 * k, 3.0, 1)
    nt.links.new(tc.outputs["Object"], mp.inputs["Vector"]); nt.links.new(mp.outputs["Vector"], gr.inputs["Vector"])
    mm = nt.nodes.new("ShaderNodeMath"); mm.operation = "POWER"; mm.inputs[1].default_value = 2.4
    nt.links.new(gr.outputs["Fac"], mm.inputs[0]); nt.links.new(mm.outputs[0], em.inputs["Strength"])
    # Rayos gruesos alrededor de los guantes y detrás.
    zap = mat("rayo", (0, 0, 0, 1), 0, 1, rgb(80, 255, 150), 9)
    core = mat("nucleo", (0, 0, 0, 1), 0, 1, rgb(210, 255, 225), 12)
    random.seed(11)
    for gi, g in enumerate([o for o in body if "Glove" in o.name]):
        gl, gh = bounds([g]); c = (gl + gh) / 2
        for j in range(5):
            a = random.uniform(0, math.tau)
            if math.cos(a) < -0.2: a = math.pi - a  # hacia la derecha, arriba o abajo: nunca encima del título
            start = c + Vector((math.cos(a) * 0.35, 0.4, math.sin(a) * 0.35))
            end = c + Vector((math.cos(a) * 1.9, 0.9, math.sin(a) * 1.5))
            bolt(sc, start, end, 6, 0.24, 0.06, zap, gi * 20 + j, 1)
            bolt(sc, start + Vector((0, -0.02, 0)), end, 6, 0.24, 0.022, core, gi * 20 + j, 0)
    far = mat("rayo_lejos", (0, 0, 0, 1), 0, 1, rgb(60, 230, 130), 5)
    for j in range(4):
        x = mid.x + (random.uniform(-1.6, -1.2) if j % 2 else random.uniform(2.8, 5.5))
        bolt(sc, Vector((x, mid.y + 7, top + 1.5)), Vector((x + random.uniform(-1.2, 1.2), mid.y + 7, bottom - 0.5)), 8, 0.45, 0.06, far, 200 + j, 2)
    # Luz: clave blanca de frente (la cara se lee), contraluces verdes fuertes, relleno verde bajo.
    face = mid + Vector((0, 0, (top - mid.z) * 0.6))
    area(sc, "clave", (mid.x - 2.5, mid.y - 7, top + 1.2), 1600, 4, (1, 0.97, 0.93), face)
    area(sc, "relleno", (mid.x + 4, mid.y - 6, mid.z), 250, 4, (0.85, 1, 0.92), mid)
    area(sc, "contra1", (mid.x + 3.5, mid.y + 4, top + 1), 1600, 2.5, (0.25, 1, 0.5), mid)
    area(sc, "contra2", (mid.x - 3.5, mid.y + 4, top + 0.5), 1400, 2.5, (0.25, 1, 0.5), mid)
    area(sc, "abajo", (mid.x, mid.y - 3, bottom - 1), 200, 4, (0.3, 1, 0.55), mid)
    # Perspectiva cercana: los guantes, más adelante que el cuerpo, se ven más grandes.
    zoom = 0.78  # banner ancho: más cerca, de la cintura para arriba (la cabeza arriba, el cinturón queda abajo)
    d = 1.25 * H / (18 / 28) * zoom
    cz = top - 0.5 - H * zoom / 2
    # Mismo encuadre vertical que el de 1000×400 (sensor de 14.4 mm de alto); la cámara se corre a la izquierda para
    # que el personaje quede al 65 % del ancho.
    half_w = d * (14.4 * 6 / 2) / 28
    off = 0.31 * half_w  # personaje al 65.5 % del ancho: el título de PC llega al 55 %
    cam = camera(sc, Vector((mid.x - off, mid.y - d, cz + 0.2)), Vector((mid.x - off, mid.y, cz)), lens=28)
    cam.data.sensor_fit, cam.data.sensor_height = "VERTICAL", 14.4
    # Sombra a la izquierda: plano negro que se funde hacia el personaje (el título va encima).
    shade = mat("sombra", (0, 0, 0, 1), 0, 1)
    try: shade.surface_render_method = "BLENDED"
    except Exception: pass
    nt = shade.node_tree; bs = nt.nodes["Principled BSDF"]
    tc = nt.nodes.new("ShaderNodeTexCoord"); sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position, ramp.color_ramp.elements[0].color = 0.0, (0.92, 0.92, 0.92, 1)
    ramp.color_ramp.elements[1].position, ramp.color_ramp.elements[1].color = 1.0, (0, 0, 0, 1)
    nt.links.new(tc.outputs["Generated"], sep.inputs["Vector"]); nt.links.new(sep.outputs["X"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], bs.inputs["Alpha"])
    bpy.ops.mesh.primitive_plane_add(size=1, rotation=(math.pi / 2, 0, 0))
    plane = bpy.context.active_object; plane.data.materials.append(shade)
    # Entre la cámara y el fondo, detrás del personaje: cubre del borde izquierdo hasta cerca del personaje.
    py = mid.y + 2.5
    half_h = (d + 2.5) * (14.4 / 2) / 28
    left_edge = mid.x - off - (d + 2.5) * (14.4 * 6 / 2) / 28 - 1
    right = mid.x - 1.4
    plane.location = ((left_edge + right) / 2, py, cz)
    plane.scale = (right - left_edge, half_h * 2.4, 1)
    glow(sc, 0.75, 7)
    render(sc, name)

if want("banner"):
    make_banner("pose_banner.json", "banner", 25)
for tag in (ONLY or ()):
    if tag.startswith("prueba:"):  # prueba:<archivo de pose>:<giro>
        _, f, y = tag.split(":")
        make_banner(f, "prueba_" + f.replace(".json", "") + "_" + y, float(y))

# ---------------------------------------------------------------- monedas
def coin(sc, loc, rot, gold, star):
    bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=0.5, depth=0.12, location=loc, rotation=rot)
    o = bpy.context.active_object
    b = o.modifiers.new("b", "BEVEL"); b.width = 0.03; b.segments = 3
    for p in o.data.polygons: p.use_smooth = True
    o.data.materials.append(gold)
    # Estrella en relieve en la cara de arriba.
    pts = []
    for i in range(10):
        r = 0.3 if i % 2 == 0 else 0.13
        a = math.pi / 2 + i * math.pi / 5
        pts.append((math.cos(a) * r, math.sin(a) * r))
    me = bpy.data.meshes.new("estrella")
    n = len(pts)
    vs = [(x, y, 0.06) for x, y in pts] + [(x, y, 0.1) for x, y in pts] + [(0, 0, 0.1)]
    fs = [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] + [(n + i, n + (i + 1) % n, 2 * n) for i in range(n)]
    me.from_pydata(vs, [], fs)
    s = bpy.data.objects.new("estrella", me); sc.collection.objects.link(s)
    s.parent = o; s.data.materials.append(star)
    # Anillo interior.
    bpy.ops.mesh.primitive_torus_add(major_radius=0.4, minor_radius=0.022, location=(0, 0, 0.06)); r = bpy.context.active_object
    r.parent = o; r.data.materials.append(star)
    return o

STACKS = {
    "monedas_1": [((-.28, 0, .06), (0, 0, 0)), ((.3, .05, .06), (0, 0, 0)), ((.0, -.1, .18), (0, 0, 0)), ((.05, .32, .4), (math.radians(70), 0, math.radians(15)))],
    "monedas_2": [((-.3, .1, .06 + i * .13), (0, 0, 0)) for i in range(4)] + [((.32, .1, .06 + i * .13), (0, 0, 0)) for i in range(3)] + [((0, -.25, .55), (math.radians(68), 0, 0))],
    "monedas_3": [((-.36, .2, .06 + i * .13), (0, 0, 0)) for i in range(6)] + [((.36, .2, .06 + i * .13), (0, 0, 0)) for i in range(5)] + [((0, .05, .06 + i * .13), (0, 0, 0)) for i in range(3)] + [((0, -.35, .62), (math.radians(68), 0, 0))],
}
for name, coins in STACKS.items():
    if not want(name): continue
    sc = reset(384, 384)
    gold = mat("oro", rgb(255, 196, 60), 1, 0.25)
    star = mat("estrella", rgb(255, 222, 120), 1, 0.18)
    for loc, rot in coins: coin(sc, loc, rot, gold, star)
    area(sc, "clave", (-2, -3, 3), 300, 2, (1, .96, .9), (0, 0, .3))
    area(sc, "relleno", (3, -2, 1), 120, 2, (1, 1, 1), (0, 0, .3))
    area(sc, "contra", (1, 3, 2.5), 260, 2, (1, .9, .7), (0, 0, .3))
    camera(sc, (0, -3.2, 2.0), (0, 0, .3), lens=50)
    render(sc, name)

# ---------------------------------------------------------------- íconos de misiones
def icon_scene():
    sc = reset(384, 384)
    area(sc, "clave", (-3, -4, 4), 600, 3, (1, .97, .92), (0, 0, .5))
    area(sc, "relleno", (4, -2, 1.5), 200, 3, (.9, .95, 1), (0, 0, .5))
    area(sc, "contra", (2, 4, 3), 500, 2, (1, 1, 1), (0, 0, .5))
    return sc

if want("mision_ring"):
    sc = icon_scene()
    canvas = mat("lona", rgb(200, 205, 215), 0, .7)
    apron = mat("faldon", rgb(30, 40, 70), 0.2, .5)
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, .35)); o = bpy.context.active_object; o.scale = (3, 3, .7); o.data.materials.append(apron)
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, .72)); o = bpy.context.active_object; o.scale = (3.05, 3.05, .06); o.data.materials.append(canvas)
    cols = {(1, 1): rgb(220, 40, 50), (-1, -1): rgb(40, 90, 230), (1, -1): rgb(230, 230, 235), (-1, 1): rgb(230, 230, 235)}
    metal = mat("poste", rgb(190, 196, 206), 1, .25)
    for sx in (-1, 1):
        for sy in (-1, 1):
            bpy.ops.mesh.primitive_cylinder_add(radius=.08, depth=1.3, location=(sx * 1.4, sy * 1.4, 1.35)); bpy.context.active_object.data.materials.append(metal)
            bpy.ops.mesh.primitive_cylinder_add(radius=.12, depth=.25, location=(sx * 1.4, sy * 1.4, 1.95)); bpy.context.active_object.data.materials.append(mat("pad", cols[(sx, sy)], 0, .4))
    rope_r, rope_b, rope_w = mat("r", rgb(220, 40, 50), 0, .4), mat("b", rgb(40, 90, 230), 0, .4), mat("w", rgb(235, 235, 240), 0, .4)
    for h in (1.15, 1.45, 1.75):
        for side, (loc, rot, m) in enumerate((((0, -1.4, h), (0, math.pi / 2, 0), rope_r), ((0, 1.4, h), (0, math.pi / 2, 0), rope_b), ((-1.4, 0, h), (math.pi / 2, 0, 0), rope_w), ((1.4, 0, h), (math.pi / 2, 0, 0), rope_r))):
            bpy.ops.mesh.primitive_cylinder_add(radius=.035, depth=2.8, location=loc, rotation=rot); bpy.context.active_object.data.materials.append(m)
    camera(sc, (3.6, -5.2, 4.2), (0, 0, .9), lens=50)
    render(sc, "mision_ring")

if want("mision_cinturon"):
    sc = icon_scene()
    leather = mat("cuero", rgb(26, 24, 30), 0, .45)
    gold = mat("oro", rgb(255, 196, 60), 1, .22)
    red = mat("rojo", rgb(200, 30, 40), 0.1, .4)
    # Correa de cuero doblada en arco.
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, .3, 0)); band = bpy.context.active_object
    band.scale = (4.6, .12, .8)
    bpy.ops.object.transform_apply(scale=True)
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.subdivide(number_cuts=24); bpy.ops.object.mode_set(mode="OBJECT")
    bend = band.modifiers.new("arco", "SIMPLE_DEFORM"); bend.deform_method = "BEND"; bend.angle = math.radians(-70); bend.deform_axis = "Z"
    band.modifiers.new("b", "BEVEL").width = .03
    band.data.materials.append(leather)
    # Costuras doradas a lo largo.
    for z in (-.32, .32):
        bpy.ops.mesh.primitive_cube_add(size=1, location=(0, .22, z)); st = bpy.context.active_object
        st.scale = (4.5, .02, .04); bpy.ops.object.transform_apply(scale=True)
        bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.subdivide(number_cuts=24); bpy.ops.object.mode_set(mode="OBJECT")
        bb = st.modifiers.new("arco", "SIMPLE_DEFORM"); bb.deform_method = "BEND"; bb.angle = math.radians(-70); bb.deform_axis = "Z"
        st.data.materials.append(gold)
    # Placa central dorada con estrella y placas laterales.
    bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=.85, depth=.18, location=(0, -.5, 0), rotation=(math.pi / 2, 0, 0)); p = bpy.context.active_object
    p.modifiers.new("b", "BEVEL").width = .05; p.data.materials.append(gold)
    bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=.6, depth=.05, location=(0, -.6, 0), rotation=(math.pi / 2, 0, 0)); bpy.context.active_object.data.materials.append(red)
    pts = []
    for i in range(10):
        r = .45 if i % 2 == 0 else .2
        a = math.pi / 2 + i * math.pi / 5
        pts.append((math.cos(a) * r, math.sin(a) * r))
    me = bpy.data.meshes.new("e"); n = len(pts)
    me.from_pydata([(x, -.64, y) for x, y in pts] + [(x, -.72, y) for x, y in pts] + [(0, -.74, 0)], [], [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] + [(n + i, n + (i + 1) % n, 2 * n) for i in range(n)])
    s = bpy.data.objects.new("e", me); sc.collection.objects.link(s); s.data.materials.append(gold)
    for sx in (-1, 1):
        bpy.ops.mesh.primitive_cube_add(size=1, location=(sx * 1.25, -.25, 0)); o = bpy.context.active_object
        o.scale = (.5, .12, .7); o.rotation_euler = (0, 0, -sx * .35); o.modifiers.new("b", "BEVEL").width = .04; o.data.materials.append(gold)
    camera(sc, (0, -6, .8), (0, 0, 0), lens=50)
    render(sc, "mision_cinturon")

if want("mision_costal"):
    sc = icon_scene()
    leather = mat("cuero", rgb(170, 30, 36), 0, .45)
    band = mat("banda", rgb(30, 30, 34), 0, .5)
    chain = mat("cadena", rgb(170, 175, 185), 1, .3)
    bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=.7, depth=2.6, location=(0, 0, 0)); o = bpy.context.active_object
    o.modifiers.new("b", "BEVEL").width = .25; o.modifiers[-1].segments = 6
    for f in o.data.polygons: f.use_smooth = True
    o.data.materials.append(leather)
    for z in (-1.0, 1.0):
        bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=.72, depth=.18, location=(0, 0, z)); bpy.context.active_object.data.materials.append(band)
    for i in range(4):
        a = i * math.pi / 2
        bpy.ops.mesh.primitive_cylinder_add(radius=.025, depth=1.0, location=(math.cos(a) * .3, math.sin(a) * .3, 1.75), rotation=(math.sin(a) * .5, -math.cos(a) * .5, 0))
        bpy.context.active_object.data.materials.append(chain)
    camera(sc, (2.2, -5.5, 1.2), (0, 0, .2), lens=50)
    render(sc, "mision_costal")

if want("mision_esquiva"):
    sc = icon_scene()
    body = character(sc, "esquive.json")
    lo, hi = bounds(body); mid = (lo + hi) / 2
    # Estelas verdes de velocidad detrás del cuerpo.
    trail = mat("estela", (0, 0, 0, 1), 0, 1, GREEN, 6)
    for i, dz in enumerate((-.6, 0, .6, 1.2)):
        bpy.ops.mesh.primitive_cylinder_add(radius=.04, depth=2.2 - i * .3, location=(mid.x + 1.9, mid.y + .5, mid.z + dz), rotation=(0, math.pi / 2, 0))
        bpy.context.active_object.data.materials.append(trail)
    size = max(hi.x - lo.x, hi.z - lo.z) + 1.6
    camera(sc, (mid.x - 1.5, mid.y - 14, mid.z + .6), (mid.x + .4, mid.y, mid.z), lens=50, ortho=size)
    glow(sc, .7, 6)
    render(sc, "mision_esquiva")

# ---------------------------------------------------------------- festejos del pase (pose real del clip)
RED = rgb(196, 32, 40)
FEST = {"puno_arriba": None, "musculo": rgb(70, 150, 255), "patada": None, "baile": None, "shuffle": rgb(60, 220, 200)}
for fid, aura in FEST.items():
    name = "festejo_" + fid
    if not want(name) or not os.path.exists(os.path.join(SRC, "fest_" + fid + ".json")): continue
    sc = icon_scene()
    body = character(sc, "fest_" + fid + ".json", glove=RED, glowing=False)
    lo, hi = bounds(body); mid = (lo + hi) / 2
    if aura:  # los exclusivos llevan brillo con rayos de su color
        zap = mat("aura", (0, 0, 0, 1), 0, 1, aura, 10)
        random.seed(7)
        for j in range(7):
            a = j / 7 * math.tau
            c = mid + Vector((math.cos(a) * 1.2, 1.0, math.sin(a) * 2.2))
            bolt(sc, c, c + Vector((math.cos(a) * 1.4, 0.2, math.sin(a) * 1.4)), 5, 0.25, 0.05, zap, 50 + j, 1)
        area(sc, "aura", (mid.x, mid.y + 3, mid.z), 900, 3, aura[:3], mid)
        halo = mat("halo", (0, 0, 0, 1), 0, 1, aura, 1)
        bpy.ops.mesh.primitive_plane_add(size=1, location=(mid.x, mid.y + 2.5, mid.z), rotation=(math.pi / 2, 0, 0)); o = bpy.context.active_object
        o.scale = (hi.z - lo.z, hi.z - lo.z, 1); o.data.materials.append(halo)
        nt = halo.node_tree; tc = nt.nodes.new("ShaderNodeTexCoord"); gr = nt.nodes.new("ShaderNodeTexGradient"); gr.gradient_type = "SPHERICAL"
        mp = nt.nodes.new("ShaderNodeMapping"); mp.inputs["Scale"].default_value = (2.0, 2.0, 1)
        nt.links.new(tc.outputs["Object"], mp.inputs["Vector"]); nt.links.new(mp.outputs["Vector"], gr.inputs["Vector"])
        mm = nt.nodes.new("ShaderNodeMath"); mm.operation = "MULTIPLY"; mm.inputs[1].default_value = 3
        nt.links.new(gr.outputs["Fac"], mm.inputs[0]); nt.links.new(mm.outputs[0], nt.nodes["Principled BSDF"].inputs["Emission Strength"])
        b = nt.nodes["Principled BSDF"]; b.inputs["Alpha"].default_value = 1
        # transparente donde no brilla
        nt.links.new(gr.outputs["Fac"], b.inputs["Alpha"])
        try: halo.blend_method = "BLEND"
        except Exception: pass
    size = max(hi.x - lo.x, hi.z - lo.z) * 1.3
    camera(sc, (mid.x - 2.5, mid.y - 14, mid.z + 1.5), (mid.x, mid.y, mid.z), lens=50, ortho=size)
    glow(sc, .8, 6)
    render(sc, name)

# ---------------------------------------------------------------- escudo del nivel y corona con laureles
def laurel(sc, side, material, cx, cz, radius, leaves=7):
    for i in range(leaves):
        t = 0.15 + i / leaves * 0.75
        a = math.pi * (1.5 - side * t)  # de abajo hacia arriba por un lado
        x, z = cx + math.cos(a) * radius, cz + math.sin(a) * radius
        bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=8, radius=0.22, location=(x, 0, z))
        o = bpy.context.active_object; o.scale = (0.42, 0.22, 1.0)
        o.rotation_euler = (0, -a + side * 0.45, 0)  # a lo largo del arco, un poco hacia afuera
        for f in o.data.polygons: f.use_smooth = True
        o.data.materials.append(material)

if want("escudo"):
    sc = icon_scene()
    green = mat("verde", rgb(20, 170, 90), 0.2, 0.35)
    rim = mat("borde", rgb(120, 255, 170), 0.6, 0.25, rgb(60, 255, 140), 0.6)
    # Silueta de escudo: arriba recto y abajo en punta.
    pts = []
    for i in range(41):
        t = i / 40
        x = -1 + 2 * t
        pts.append((x, 1.1 - 0.12 * math.sin(t * math.pi)))
    for i in range(41):
        t = i / 40
        a = math.pi * t
        pts.append((math.cos(a) * 1.0, -0.2 - math.sin(a) * 0.0 - (1 - abs(math.cos(a))) * 1.25 + 0.0))
    pts = pts[:41] + list(reversed([(math.cos(math.pi * t / 40), 0.2 - math.sin(math.pi * t / 40) * 1.5) for t in range(41)]))[::-1]
    def plate(scale, depth, y, m):
        n = len(pts)
        vs = [(x * scale, y, z * scale) for x, z in pts] + [(x * scale, y + depth, z * scale) for x, z in pts]
        fs = [tuple(range(n))[::-1], tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
        me = bpy.data.meshes.new("escudo"); me.from_pydata(vs, [], fs); me.validate()
        o = bpy.data.objects.new("escudo", me); sc.collection.objects.link(o); o.data.materials.append(m)
        b = o.modifiers.new("b", "BEVEL"); b.width = 0.05 * scale; b.segments = 3
        return o
    plate(1.0, 0.25, 0.1, rim)
    plate(0.86, 0.25, -0.05, green)
    leaf = mat("laurel", rgb(60, 200, 100), 0.3, 0.35)
    laurel(sc, 1, leaf, 0, -0.1, 1.35); laurel(sc, -1, leaf, 0, -0.1, 1.35)
    camera(sc, (0, -8, 0.1), (0, 0, 0.1), lens=50, ortho=3.4)
    glow(sc, .5, 5)
    render(sc, "escudo")

if want("corona"):
    # v2: corona 3D de metal dorado (mismo oro que las monedas) con laureles en relieve.
    sc = reset(384, 384)
    sc.world.node_tree.nodes["Background"].inputs[0].default_value = (0.35, 0.3, 0.25, 1)
    gold = mat("oro", rgb(255, 196, 60), 1, 0.25)
    dark = mat("oro_oscuro", rgb(200, 130, 30), 1, 0.35)
    gem = mat("gema", rgb(220, 30, 45), 0.0, 0.08)
    gem.node_tree.nodes["Principled BSDF"].inputs["Emission Color"].default_value = rgb(255, 40, 60)
    gem.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = 0.6
    # Aro: tubo con grosor.
    bpy.ops.mesh.primitive_cylinder_add(vertices=72, radius=1.0, depth=0.55, location=(0, 0, 0), end_fill_type="NOTHING")
    ring_ = bpy.context.active_object
    sol = ring_.modifiers.new("s", "SOLIDIFY"); sol.thickness = 0.12
    ring_.modifiers.new("b", "BEVEL").width = 0.03
    for f in ring_.data.polygons: f.use_smooth = True
    ring_.data.materials.append(gold)
    for z in (-0.27, 0.27):
        bpy.ops.mesh.primitive_torus_add(major_radius=1.04, minor_radius=0.06, major_segments=72, location=(0, 0, z))
        o = bpy.context.active_object; o.data.materials.append(dark)
        for f in o.data.polygons: f.use_smooth = True
    # Picos con bolita y gemas en el aro.
    for i in range(7):
        a_ = math.radians(-90 + (i - 3) * 30)
        x, y = math.cos(a_) * 1.0, math.sin(a_) * 1.0
        h = 0.85 if i % 2 == 0 else 0.6
        bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.28, radius2=0.02, depth=h, location=(x, y, 0.27 + h / 2))
        o = bpy.context.active_object; o.rotation_euler = (0, 0, a_ + math.pi / 4); o.data.materials.append(gold)
        o.modifiers.new("b", "BEVEL").width = 0.02
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.09, location=(x, y, 0.27 + h + 0.04)); bpy.context.active_object.data.materials.append(gold)
        if i % 2 == 0:
            bpy.ops.mesh.primitive_uv_sphere_add(radius=0.11, location=(x * 1.07, y * 1.07, 0.0))
            o = bpy.context.active_object; o.scale = (1, 1, 1.25); o.data.materials.append(gem)
    # Laureles: dos ramas en arco bajo la corona, hojas en relieve.
    for side in (-1, 1):
        for k in range(8):
            t = k / 7
            ang = math.radians(270 + side * (14 + t * 100))
            x, z = math.cos(ang) * 1.55, math.sin(ang) * 1.55 - 0.1
            for off in (-1, 1):
                bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=8, radius=0.2, location=(x, -0.55, z))
                leaf = bpy.context.active_object
                leaf.scale = (0.38, 0.22, 1.0)
                tang = ang + side * math.pi / 2
                leaf.rotation_euler = (0, -(tang - math.pi / 2) + off * 0.55, 0)
                leaf.location.x += math.cos(ang + off * 0.4) * 0.12 * off
                leaf.location.z += math.sin(ang + off * 0.4) * 0.12 * off
                for f in leaf.data.polygons: f.use_smooth = True
                leaf.data.materials.append(gold)
    area(sc, "clave", (-3, -5, 5), 700, 3, (1, .96, .88), (0, 0, .2))
    area(sc, "relleno", (4, -4, 1), 250, 3, (1, 1, 1), (0, 0, .2))
    area(sc, "contra", (1, 4, 4), 500, 2, (1, .9, .7), (0, 0, .3))
    camera(sc, (0, -7.5, 2.6), (0, 0, -0.05), lens=50)
    render(sc, "corona")

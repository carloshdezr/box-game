# Blender (sin ventana): lee un FBX de Mixamo y guarda, cuadro por cuadro, la orientación y posición de
# cada hueso en el mundo (sistema de Blender: Z arriba). La conversión a R15 la hace convertir_r15.py.
# Uso: blender -b --factory-startup --python exportar_huesos.py -- entrada.fbx salida.json
import bpy, json, sys

args = sys.argv[sys.argv.index("--") + 1:]
source, target = args[0], args[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=source, automatic_bone_orientation=False)
armature = next(o for o in bpy.context.scene.objects if o.type == "ARMATURE")
scene = bpy.context.scene
action = armature.animation_data.action if armature.animation_data else None
start, end = (int(action.frame_range[0]), int(action.frame_range[1])) if action else (scene.frame_start, scene.frame_end)
fps = scene.render.fps / scene.render.fps_base

def pack(matrix):
    q = matrix.to_quaternion()
    t = matrix.to_translation()
    return [q.w, q.x, q.y, q.z, t.x, t.y, t.z]

# Pose de descanso (T-pose del FBX): matrices de los huesos en reposo.
rest = {b.name: pack(armature.matrix_world @ b.matrix_local) for b in armature.data.bones}
frames = []
for f in range(start, end + 1):
    scene.frame_set(f)
    frames.append({b.name: pack(armature.matrix_world @ b.matrix) for b in armature.pose.bones})
json.dump({"fps": fps, "start": start, "end": end, "rest": rest, "frames": frames}, open(target, "w"))
print("OK", source, "cuadros", len(frames), "fps", fps, "huesos", len(rest))

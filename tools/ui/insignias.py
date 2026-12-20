"""blender -b --factory-startup --python tools/ui/insignias.py -- docs/referencias/arte/insignias"""
from pathlib import Path
from math import pi, sin, cos, atan2, hypot
import sys, bpy
# Comparte materiales y luz de las cajas sin ejecutar el lote del HUD.
exec(Path(__file__).with_name("hud_blender.py").read_text(encoding="utf8").split("for f in (trofeo,")[0])
OUT=os.path.abspath(OUT)
sc=reset()
sc.render.engine="CYCLES"
sc.cycles.samples=28
sc.cycles.use_denoising=True
sc.render.resolution_x=sc.render.resolution_y=1024
g=GOLD()
navy=mat("tinta",rgb(22,36,59),.55,.27)
silver=mat("plata",rgb(206,226,249),.85,.2)
copper=mat("cobre",rgb(229,121,64),.82,.24)
mint=mat("menta",rgb(48,238,155),.52,.22)
red=RED()
ivory=mat("marfil",rgb(255,245,201),.4,.25)
def polygon(points,m,y=0,depth=.24):
    n=len(points)
    verts=[(x,y+d,z) for d in (-depth/2,depth/2) for x,z in points]
    faces=[tuple(range(n)),tuple(range(n,2*n))[::-1]]+[(i,i+n,(i+1)%n+n,(i+1)%n) for i in range(n)]
    mesh=bpy.data.meshes.new("badge")
    mesh.from_pydata(verts,[],faces)
    ob=bpy.data.objects.new("relieve",mesh)
    sc.collection.objects.link(ob)
    put(ob,m,.045,False)
    ob.modifiers.new("normales","WEIGHTED_NORMAL")
def radial(n,r,inner=None):
    return [(sin(i*2*pi/n)*(inner if i%2 and inner else r),cos(i*2*pi/n)*(inner if i%2 and inner else r)) for i in reversed(range(n))]
def circle(r,m,y=0):polygon(radial(64,r),m,y,.14)
serial=0
def line(a,b,m,w=.23,y=0):
    global serial
    serial+=1
    y-=serial*.004
    x,z=a;u,v=b;l=hypot(u-x,v-z);dx=(v-z)*w/l/2;dz=(x-u)*w/l/2
    polygon([(x+dx,z+dz),(u+dx,v+dz),(u-dx,v-dz),(x-dx,z-dz)],m,y,.19)
def medal(i,m):
    for side in (-1,1):line((side*.38,.86),(side*.06,.14),[red,navy,mint][i],.36,.18)
    circle(.66,m);circle(.52,navy,-.13);circle(.45,m,-.23)
    bpy.ops.object.text_add(location=(0,-.34,0),rotation=(pi/2,0,0))
    t=bpy.context.object.data
    t.body=str(i+1);t.size=.85;t.align_x=t.align_y='CENTER';t.extrude=.032;t.bevel_depth=.014;t.materials.append(navy)
def gear():
    polygon([(sin(a)*r,cos(a)*r) for i in reversed(range(32)) for a,r in [(i*pi/16,.86 if i%4<2 else .66)]],silver)
    circle(.55,navy,-.14);circle(.42,g,-.24);circle(.235,navy,-.34)
def lock():
    bpy.ops.mesh.primitive_torus_add(major_radius=.415,minor_radius=.128,location=(0,0,.28),rotation=(pi/2,0,0))
    put(bpy.context.object,silver,0)
    polygon([(-.64,-.72),(.64,-.72),(.64,.18),(-.64,.18)],g,-.1)
    line((0,-.16),(0,-.5),navy,.16,-.29)
    circle(.135,navy,-.34)
def arrow(x,m):
    polygon([(x-.35,-.5),(x-.08,-.65),(x+.4,0),(x-.08,.65),(x-.35,.5),(x+.03,0)],m)
def draw(i):
    if i<3:medal(i,[g,silver,copper][i])
    elif i==3:gear()
    elif i==4:line((-.73,0),(-.18,-.52),mint,.34);line((-.36,-.52),(.72,.61),mint,.34)
    elif i==5:
        for s in (-1,1):line((s*.56,-.56),(-s*.56,.56),ivory,.36)
    elif i==6:lock()
    elif i==7:arrow(0,g)
    elif i in (8,9):
        line((-.76,0),(.76,0),ivory,.36)
        if i==8:line((0,-.76),(0,.76),ivory,.36)
    elif i==10:arrow(-.33,silver);arrow(.33,g)
    elif i==11:polygon([(-.46,-.9),(.02,-.08),(-.58,-.08),(.02,.85),(.63,.85),(.12,.2),(.63,.2)],g)
    elif i==12:polygon(radial(10,.92,.45),g)
    elif i==13:
        # Cuerda larga cruzada, dos empuñaduras separadas.
        curve=bpy.data.curves.new("cordon","CURVE")
        curve.dimensions="3D";curve.bevel_depth=.055;curve.bevel_resolution=5
        spline=curve.splines.new("BEZIER")
        path=[(-.73,-.26),(-.65,.25),(.26,.15),(.4,.58),(0,.88),(-.4,.58),(-.26,.15),(.65,.25),(.73,-.26)]
        spline.bezier_points.add(len(path)-1)
        for n,(x,z) in enumerate(path):
            p=spline.bezier_points[n];p.co=(x,n*.04,z)
            p.handle_left_type=p.handle_right_type="AUTO"
        o=bpy.data.objects.new("cuerda",curve);sc.collection.objects.link(o);put(o,mint,0,False)
        for s in (-1,1):
            line((s*.73,-.18),(s*.40,-.85),g,.24,-.04)
            line((s*.68,-.30),(s*.45,-.76),navy,.25,-.11)
    elif i==14:
        def pad(at,scale,m):
            bpy.ops.mesh.primitive_uv_sphere_add(segments=48,ring_count=24,location=at)
            o=bpy.context.object;o.scale=scale;put(o,m,0)
        pad((-.09,0,.27),(.64,.47,.65),red)
        pad((-.04,0,-.12),(.52,.42,.44),red)
        pad((.49,-.16,.02),(.26,.28,.42),red)
        line((-.49,-.63),(.47,-.63),navy,.52,-.22)
        for z in (-.4,-.86):line((-.5,z),(.48,z),g,.075,-.32)
        line((-.23,-.63),(.21,-.63),ivory,.23,-.35)
    else:
        polygon(radial(16,.95,.48),red);polygon(radial(12,.67,.26),g,-.2);circle(.2,ivory,-.39)
for i in range(16):
    serial=0
    old=set(sc.objects)
    draw(i)
    for obj in set(sc.objects)-old:
        obj.location+=Vector(((i%4-1.5)*2.25,0,(1.5-i//4)*2.25-(.1 if i<3 else 0)))
lights(sc,4.5)
for o in sc.objects:
    if o.type=='LIGHT':
        o.location*=2.8;o.data.energy*=6;o.data.size*=2.15
sc.camera.location=(0,-20,0)
sc.camera.rotation_euler=(pi/2,0,0)
render(sc,"RevisionCuerdaGuante")

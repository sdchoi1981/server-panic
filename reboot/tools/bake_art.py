"""Original Data Center Tycoon asset source. Run inside Blender 4.x."""
import bpy
import math
import json
import sys
from pathlib import Path
from mathutils import Vector

OUT=Path(sys.argv[sys.argv.index("--")+1]).resolve() if "--" in sys.argv else Path("reboot/assets/baked").resolve()
OUT.mkdir(parents=True,exist_ok=True)
HEIGHTS=[1.62,1.70,1.20,.86,1.03,1.34,1.08,1.46,1.14,1.68,1.78,1.52,.80,1.44,.72,1.30,1.42,1.12,1.30,1.74]
NAMES=["compute","database","switch","cooling","ups","firewall","cache","router","balancer","backup","gpu","object","generator","pdu","liquid","air","ddos","intrusion","monitor","accelerator"]
def mat(name,color,metal=0,rough=.42,emission=0):
    m=bpy.data.materials.new(name); m.diffuse_color=(*color,1); m.use_nodes=True
    n=m.node_tree.nodes.get("Principled BSDF")
    n.inputs["Base Color"].default_value=(*color,1)
    n.inputs["Metallic"].default_value=metal
    n.inputs["Roughness"].default_value=rough
    if emission:
        n.inputs["Emission Color"].default_value=(*color,1)
        n.inputs["Emission Strength"].default_value=emission
    return m
M={}
def palette():
    global M
    M={k:mat(k,*v) for k,v in {
        "shell":((.09,.15,.28),.25,.30),"steel":((.37,.49,.72),.32,.30),
        "black":((.014,.024,.042),.22,.52),"white":((.89,.94,1),.16,.30),
        "blue":((.025,.40,.94),.22,.25),"led":((.025,.78,1),.08,.25,2.7),
        "green":((.04,.68,.43),.25,.38,1.2),"gold":((1,.49,.035),.22,.28),
        "copper":((.72,.30,.13),.66,.32),"rubber":((.033,.039,.05),0,.75),
        "glass":((.08,.24,.42),.65,.18),"fabric":((.22,.39,.62),0,.8),
        "skin":((.68,.43,.27),0,.60)}.items()}
def reset():
    bpy.ops.object.select_all(action="SELECT"); bpy.ops.object.delete(use_global=False)
    for m in list(bpy.data.meshes):
        if not m.users: bpy.data.meshes.remove(m)
    for m in list(bpy.data.materials):
        if not m.users: bpy.data.materials.remove(m)
    palette()
def finish(o,name,material,bevel):
    o.name=name; o.data.materials.append(M[material])
    if bevel:
        b=o.modifiers.new("Manufactured radius","BEVEL"); b.width=bevel; b.segments=5
        b.affect="EDGES"
        w=o.modifiers.new("Weighted surface normals","WEIGHTED_NORMAL"); w.keep_sharp=True
    return o
def cube(name,pos,dim,material,bevel=.012):
    bpy.ops.mesh.primitive_cube_add(size=1,location=pos)
    o=bpy.context.object; o.dimensions=dim
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    return finish(o,name,material,min(bevel,min(dim)*.22))
def cyl(name,pos,r,depth,material,front=False):
    bpy.ops.mesh.primitive_cylinder_add(vertices=32,radius=r,depth=depth,location=pos,rotation=(math.pi/2,0,0) if front else (0,0,0))
    return finish(bpy.context.object,name,material,min(.012,depth*.16))
def sphere(name,pos,scale,material):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=12,location=pos)
    o=bpy.context.object; o.scale=scale
    for f in o.data.polygons: f.use_smooth=True
    return finish(o,name,material,0)
def rod(name,a,b,r,material):
    a,b=Vector(a),Vector(b); delta=b-a
    o=cyl(name,(a+b)/2,r,delta.length,material)
    o.rotation_euler=delta.to_track_quat("Z","Y").to_euler()
    return o
def screw(x,z,y=-.365):
    cyl("Fastener",(x,y,z),.013,.012,"steel",True)
def fan(x,z,r,y=-.366):
    cyl("Fan surround",(x,y,z),r,.035,"steel",True)
    cyl("Fan cavity",(x,y-.023,z),r*.86,.025,"black",True)
    for j in range(7):
        a=j*math.tau/7
        blade=cube("Curved impeller",(x+math.cos(a)*r*.43,y-.043,z+math.sin(a)*r*.43),(r*.67,.018,r*.20),"steel",.008)
        blade.rotation_euler.y=-a+.35
    cyl("Fan hub",(x,y-.052,z),r*.24,.03,"blue",True)
def housing(h,utility=False):
    cube("Recessed plinth",(0,0,.035),(.75,.76,.07),"rubber",.025)
    cube("Powder-coated enclosure",(0,0,h/2+.06),(.73,.70,h),"white" if utility else "shell",.075)
    cube("Top cap",(0,0,h+.06),(.78,.75,.09),"steel",.035)
    cube("Recessed front",(0,-.345,h/2+.06),(.59,.075,h*.86),"black",.025)
    for side in [-1,1]:
        cube("Rack extrusion",(side*.31,-.355,h/2+.06),(.045,.07,h*.93),"steel",.01)
        cube("Side service cover",(side*.35,0,h*.52),(.026,.55,h*.73),"shell" if utility else "steel")
        for j in range(8):
            cube("Side ventilation",(side*.366,0,h*.35+j*h*.045),(.012,.38,.016),"black",.003)
        for z in [.13,h-.04]: screw(side*.31,z)
    for k in range(3):
        cube("Amber side accent",(.382,-.02,h*.42+k*.12),(.035,.32,.075),"gold",.016)
    cube("Rear access panel",(0,.35,h/2+.06),(.55,.035,h*.8),"black")
    for j in range(4):
        cube("Rear connector",(0,.374,h*.23+j*h*.15),(.39,.025,.045),"steel")
def row(z,h,count,accent="led"):
    cube("Removable module",(0,-.38,z),(.55,.065,h),"shell",.025)
    for j in range(count):
        x=-.24+(j+.5)*.48/count
        cube("Hot swap tray",(x,-.424,z),(.42/count,.045,h*.65),"steel",.012)
        cube("Tray latch",(x,-.452,z),(.26/count,.012,h*.15),"black",.002)
        cube("Status light",(x,-.46,z+h*.19),(.017,.01,.012),accent,.002)
def ports(z,count):
    cube("Switch face",(0,-.387,z),(.55,.055,.12),"steel",.008)
    for j in range(count):
        x=-.24+(j+.5)*.48/count
        cube("Ethernet socket",(x,-.423,z),(.34/count,.024,.043),"black",.003)
        cube("Link light",(x,-.443,z+.037),(.014,.008,.012),"green",.002)
def screen(z):
    cube("Instrument bezel",(0,-.39,z),(.48,.045,.22),"black")
    cube("Control display",(0,-.42,z),(.43,.014,.17),"glass",.005)
    for j in range(5):
        h=.035+(j*7%4)*.025
        cube("Live graph",(-.15+j*.075,-.433,z-.055+h/2),(.04,.008,h),"led",.002)
def grille(z,h):
    cube("Intake recess",(0,-.39,z),(.53,.04,h),"black")
    for j in range(8):
        cube("Intake louver",(0,-.419,z-h*.42+j*h*.12),(.49,.025,.018),"steel",.004)
def equipment(i):
    h=HEIGHTS[i]
    housing(h,i in [3,4,12,13,14,15])
    if i in [0,1,6,9,11]:
        n={0:8,1:6,6:4,9:4,11:7}[i]; d={0:2,1:4,6:3,9:2,11:5}[i]
        pitch=(h-.30)/n
        for j in range(n): row(.20+pitch*(j+.5),pitch*.82,d)
    elif i in [2,7,8,16]:
        n=5 if i in [2,7] else 3
        for j in range(n): ports(.22+j*.17,8 if i in [2,16] else 6)
        if i!=2: screen(h-.23)
    elif i in [5,17,18]:
        grille(.40,.37); screen(h-.28)
    elif i in [10,19]:
        n=4 if i==10 else 3
        for j in range(n):
            z=.27+j*(h-.5)/(n-1)
            if i==10:
                fan(-.14,z,.11); fan(.14,z,.11)
            else: fan(0,z,.17)
    elif i==3: grille(.38,.44); fan(0,h-.13,.17)
    elif i==4:
        for j in range(4): row(.22+j*.16,.12,2,"green")
        screen(h-.16)
    elif i==12:
        cube("Generator acoustic canopy",(0,0,h*.62),(.78,.74,h*.56),"gold",.035)
        grille(.38,.32)
        rod("Exhaust riser",(-.24,.18,h),(-.24,.18,h+.18),.05,"steel")
        rod("Exhaust outlet",(-.24,.18,h+.18),(.06,.18,h+.18),.045,"steel")
    elif i==13:
        for j in range(6): row(.22+j*.15,.11,1,"green")
        screen(h-.22)
    elif i==14:
        for side in [-1,1]:
            rod("Coolant line",(side*.20,-.43,.14),(side*.20,-.43,.56),.043,"blue" if side<0 else "copper")
            rod("Manifold",(side*.20,-.43,.56),(side*.06,-.43,.56),.043,"blue" if side<0 else "copper")
        for x in [-.16,.16]: cyl("Top coupling",(x,0,h+.10),.09,.06,"steel")
    elif i==15: fan(0,.40,.23); fan(0,.99,.21)
    return h+.17
def dock(key):
    if key=="equipment": return equipment(0)
    if key=="rooms":
        cube("Room foundation",(0,0,.04),(1.25,1.0,.08),"steel",.03)
        cube("Back wall",(0,.46,.45),(1.25,.08,.85),"white",.03)
        cube("Side wall",(-.58,0,.45),(.08,1.0,.85),"white",.03)
        cube("Desk surface",(0,.12,.43),(.85,.47,.07),"white")
        for x in [-.33,.33]:
            for y in [-.05,.29]: cube("Desk leg",(x,y,.23),(.06,.06,.40),"steel")
        cube("Monitor",(0,.16,.66),(.47,.07,.29),"shell",.018)
        cube("Monitor glass",(0,.113,.66),(.42,.014,.24),"glass",.008)
        cyl("Chair base",(0,-.29,.10),.23,.07,"steel")
        cyl("Chair column",(0,-.29,.22),.04,.22,"steel")
        cube("Seat",(0,-.29,.36),(.40,.37,.09),"fabric",.035)
        cube("Chair back",(0,-.47,.53),(.40,.09,.34),"fabric",.035)
        return 1.0
    if key=="staff":
        for x,y in [(-.25,.10),(.25,-.07)]:
            sphere("Uniform",(x,y,.36),(.20,.13,.28),"fabric")
            sphere("Head",(x,y,.67),(.16,.15,.18),"skin")
            sphere("Helmet",(x,y,.79),(.18,.17,.10),"white")
            cyl("Helmet brim",(x,y,.75),.19,.035,"white")
            cube("ID badge",(x+.07,y-.13,.46),(.07,.025,.10),"steel")
        return .95
    if key=="clients":
        cube("Briefcase",(0,0,.43),(1.06,.34,.70),"blue",.05)
        cube("Lid seam",(0,-.18,.54),(1.0,.025,.055),"steel")
        cube("Lock",(0,-.20,.48),(.18,.045,.13),"gold",.02)
        for x in [-.22,.22]: rod("Handle support",(x,0,.76),(x,0,.94),.045,"steel")
        rod("Handle",(-.22,0,.94),(.22,0,.94),.045,"shell")
        return 1.0
    if key=="upgrade":
        for j in range(3):
            h=.32+j*.25; x=-.42+j*.42
            cube("Growth column",(x,0,h/2),(.35,.43,h),["steel","blue","green"][j],.035)
        return 1.05
    for x in [-.30,.30]:
        for y in [-.30,.30]:
            h=.35+(.20 if x*y>0 else 0)
            cube("Expansion module",(x,y,h/2),(.53,.53,h),"blue" if x*y>0 else "white",.035)
    return .85
def export(name):
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath=str(OUT/(name+".glb")),export_format="GLB",use_selection=True,export_apply=True)
def lighting(h):
    scene=bpy.context.scene
    scene.render.engine="CYCLES"; scene.cycles.samples=12; scene.cycles.use_denoising=True
    scene.render.resolution_x=320; scene.render.resolution_y=320; scene.render.resolution_percentage=100
    scene.render.film_transparent=True
    scene.render.image_settings.file_format="PNG"; scene.render.image_settings.color_mode="RGBA"
    scene.world.color=(.22,.22,.22)
    def area(name,pos,power,color,size):
        data=bpy.data.lights.new(name,"AREA"); data.energy=power; data.color=color; data.shape="DISK"; data.size=size
        o=bpy.data.objects.new(name,data); scene.collection.objects.link(o); o.location=pos
        o.rotation_euler=(Vector((0,0,h*.48))-o.location).to_track_quat("-Z","Y").to_euler()
    area("Key",(-3,-4,5),450,(1,.92,.83),3)
    area("Fill",(4,-2,3),280,(.72,.85,1),4)
    area("Rim",(1,3,4),500,(.85,.92,1),2.5)
    data=bpy.data.cameras.new("Product camera"); camera=bpy.data.objects.new("Product camera",data)
    scene.collection.objects.link(camera); camera.location=(3,-5,3)
    camera.rotation_euler=(Vector((0,0,h*.46))-camera.location).to_track_quat("-Z","Y").to_euler()
    data.type="ORTHO"; data.ortho_scale=max(1.55,h*1.25+.20); scene.camera=camera
def icon(name,h):
    lighting(h)
    bpy.context.scene.render.filepath=str(OUT/(name+".png"))
    bpy.ops.render.render(write_still=True)
for i,name in enumerate(NAMES):
    reset(); h=equipment(i); key=f"equipment_{i:02d}"
    export(key); icon(key,h)
for key in ["equipment","rooms","staff","clients","upgrade","expand"]:
    reset(); h=dock(key); icon("dock_"+key,h)
(OUT/"manifest.json").write_text(json.dumps({"version":1,"equipment":NAMES,"dock":["equipment","rooms","staff","clients","upgrade","expand"]},indent=2))

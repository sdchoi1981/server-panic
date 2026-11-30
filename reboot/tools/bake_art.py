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
        "shell":((.055,.10,.21),.12,.32),"steel":((.22,.32,.55),.20,.30),
        "black":((.014,.024,.042),.22,.52),"white":((.77,.85,.95),.08,.32),
        "blue":((.025,.40,.94),.22,.25),"led":((.015,.72,1),.0,.28,4.0),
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
    cube("Soft rubber plinth",(0,0,.035),(.77,.77,.07),"rubber",.032)
    cube("Rounded continuous enclosure",(0,.015,h/2+.06),(.82,.77,h),"white" if utility else "shell",.167)
    cube("Rounded crown",(0,.015,h-.015),(.79,.74,.22),"steel",.098)
    for j in range(4):
        cube("Visible top cooling vent",(-.18+j*.12,.025,h+.101),(.058,.31,.023),"black",.009)
    cube("Deep front face",(0,-.382,h/2+.055),(.64,.085,h*.84),"black",.065)
    for side in [-1,1]:
        cube("Rounded rack corner rail",(side*.339,-.393,h/2+.06),(.09,.092,h*.86),"steel",.042)
        for j in range(5):
            cube("Visible side ventilation",(side*.416,.025,h*.31+j*h*.085),(.024,.35,.028),"black",.008)
        cube("Side cyan status window",(side*.421,.025,h*.73),(.030,.35,.055),"led",.012)
    for j in range(2):
        cube("Rounded amber side light",(.428,-.025,h*.46+j*.13),(.035,.27,.054),"gold",.014)
    cube("Rear access panel",(0,.402,h/2+.06),(.56,.052,h*.77),"steel",.038)
    for j in range(4):
        cube("Rear connector",(0,.438,h*.27+j*h*.13),(.37,.026,.044),"black",.008)
    cube("Rear service indicator",(.17,.444,h*.82),(.072,.026,.055),"led",.012)
def row(z,h,count,accent="led"):
    cube("Removable module",(0,-.430,z),(.55,.065,h),"shell",.028)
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
        n={0:5,1:5,6:4,9:4,11:6}[i]; d={0:2,1:4,6:3,9:2,11:5}[i]
        pitch=(h-.30)/n
        for j in range(n): row(.20+pitch*(j+.5),pitch*.82,d)
    elif i in [2,7,8,16]:
        n=5 if i in [2,7] else 3
        for j in range(n): ports(.22+j*.17,8 if i in [2,16] else 6)
        if i!=2: screen(h-.23)
        else:
            for j in range(3):
                z=.25+j*.17
                tube("Patch cable",[(.19,-.46,z),(.25,-.49,z+.05),(.25,-.49,z+.14),(.10,-.46,z+.17)],.012,"gold")
    elif i in [5,17,18]:
        grille(.40,.37); screen(h-.28)
        for j in range(3): cube("Security status",(.34,-.40,.22+j*.16),(.035,.04,.075),"green",.01)
    elif i in [10,19]:
        n=4 if i==10 else 3
        for j in range(n):
            z=.27+j*(h-.5)/(n-1)
            if i==10:
                fan(-.14,z,.11); fan(.14,z,.11)
            else: fan(0,z,.17)
    elif i==3:
        fan(0,.27,.18); fan(0,.67,.16)
        tube("External coolant loop",[(.32,.05,.15),(.39,.05,.32),(.39,.05,.72),(.20,.05,.88)],.044,"led")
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
    # Exaggerate proportions while preserving one-tile footprint. Status bands remain readable at gameplay zoom.
    if i in [0,1,6,9,11]:
        for j in range({0:5,1:4,6:3,9:3,11:5}[i]):
            z=.24+j*(h-.38)/max(1,{0:5,1:4,6:3,9:3,11:5}[i]-1)
            cube("Chunky illuminated status band",(-.055,-.488,z),(.36,.030,.081),"led",.015)
            cube("Service LED",(.22,-.488,z),(.063,.029,.063),"gold",.013)
    for obj in list(bpy.context.scene.objects):
        if obj.type=="MESH":
            obj.location.z*=.79
            obj.scale.z*=.79
    return (h+.17)*.79
def dock(key):
    if key=="equipment":
        for j in range(3):
            z=.17+j*.27
            cube("Server module",(0,0,z),(.98,.66,.24),"blue",.105)
            cube("Rounded module shoulder",(0,0,z+.085),(.96,.65,.09),"shell",.035)
            cube("Bright status bar",(-.09,-.348,z),(.48,.045,.085),"led",.020)
            for x in [.23,.36]: sphere("Round gold status light",(x,-.351,z),(.045,.025,.045),"gold")
        return .86
    if key=="rooms":
        cube("Room foundation",(0,0,.04),(1.25,1.0,.08),"steel",.03)
        extra_palette()
        cube("Back glazing",(0,.46,.45),(1.25,.035,.76),"pane",.013)
        cube("Side glazing",(-.58,0,.45),(.035,1.0,.76),"pane",.013)
        for x in [-.58,0,.58]: cube("Blue glass upright",(x,.46,.46),(.055,.06,.84),"blue",.020)
        for y in [-.46,0,.46]: cube("Side glass upright",(-.58,y,.46),(.06,.055,.84),"blue",.020)
        cube("Back header",(0,.46,.87),(1.27,.095,.09),"blue",.030)
        cube("Side header",(-.58,0,.87),(.095,1.0,.09),"blue",.030)
        cyl("Plant pot",(.43,-.16,.14),.12,.18,"cream")
        for j in range(5):
            t=j*math.tau/5
            sphere("Plant leaf",(.43+.10*math.cos(t),-.16+.10*math.sin(t),.29),(.10,.065,.13),"leaf")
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
        extra_palette()
        character(-.29,.04,False,.80)
        character(.27,-.02,True,.72)
        return .90
    if key=="legacy_staff":
        for x,y in [(-.25,.10),(.25,-.07)]:
            sphere("Uniform",(x,y,.36),(.20,.13,.28),"fabric")
            sphere("Head",(x,y,.67),(.16,.15,.18),"skin")
            sphere("Helmet",(x,y,.79),(.19,.18,.12),"white")
            for dx in [-.058,.058]:
                sphere("Eye",(x+dx,y-.139,.685),(.027,.016,.036),"black")
                sphere("Eye shine",(x+dx+.008,y-.151,.697),(.009,.006,.010),"white")
                sphere("Cheek",(x+dx*1.5,y-.13,.63),(.031,.015,.020),"copper")
            sphere("Smile",(x,y-.151,.625),(.035,.010,.017),"black")
            cyl("Helmet brim",(x,y,.75),.19,.035,"white")
            cube("ID badge",(x+.07,y-.13,.46),(.07,.025,.10),"steel")
        return .95
    if key=="clients":
        cube("Briefcase",(0,0,.43),(1.06,.39,.70),"blue",.125)
        cube("Lid seam",(0,-.207,.54),(.94,.026,.043),"shell",.014)
        cube("Lock",(0,-.23,.48),(.18,.045,.13),"gold",.024)
        for x in [-.22,.22]: rod("Handle support",(x,0,.76),(x,0,.94),.045,"steel")
        tube("Rounded carry handle",[(-.22,0,.80),(-.22,0,.94),(0,0,.98),(.22,0,.94),(.22,0,.80)],.062,"gold")
        for x,z,r in [(-.13,.40,.12),(0,.47,.16),(.15,.40,.12)]:
            sphere("Cloud badge",(x,-.243,z),(r,.05,r*.8),"white")
        return 1.0
    if key=="upgrade":
        for j in range(3):
            h=.32+j*.25; x=-.42+j*.42
            cube("Growth column",(x,0,h/2),(.35,.43,h),["steel","blue","green"][j],.055)
        tube("Rising arrow",[(-.50,-.22,.49),(-.16,-.22,.70),(.19,-.22,.86),(.55,-.22,1.14)],.078,"green")
        for x,z in [(.33,1.14),(.55,.92)]:rod("Arrow tip",(x,-.22,z),(.55,-.22,1.14),.078,"green")
        return 1.27
    for x in [-.30,.30]:
        for y in [-.30,.30]:
            h=.35+(.20 if x*y>0 else 0)
            cube("Expansion module",(x,y,h/2),(.53,.53,h),"blue" if x*y>0 else "white",.075)
    return .85
def export(name):
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath=str(OUT/(name+".glb")),export_format="GLB",use_selection=True,export_apply=True)
def lighting(h):
    scene=bpy.context.scene
    scene.render.engine="CYCLES"; scene.cycles.samples=48; scene.cycles.use_denoising=True
    scene.render.resolution_x=320; scene.render.resolution_y=320; scene.render.resolution_percentage=100
    scene.render.film_transparent=True
    scene.render.image_settings.file_format="PNG"; scene.render.image_settings.color_mode="RGBA"
    scene.world.color=(.10,.10,.10)
    scene.view_settings.view_transform="AgX"
    if "AgX - Medium High Contrast" in [x.identifier for x in scene.view_settings.bl_rna.properties["look"].enum_items]:
        scene.view_settings.look="AgX - Medium High Contrast"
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
    data.type="ORTHO"; data.ortho_scale=max(1.40,h*1.22+.16); scene.camera=camera
def icon(name,h):
    lighting(h)
    bpy.context.scene.render.filepath=str(OUT/(name+".png"))
    bpy.ops.render.render(write_still=True)
def prop(key):
    if key=="fascia":
        cube("Rounded facade sign",(0,0,.25),(2.5,.33,.50),"blue",.14)
        cube("Upper cap",(0,0,.48),(2.45,.36,.12),"white",.05)
        cube("Lower trim",(0,-.17,.10),(2.35,.08,.10),"led",.04)
    elif key=="canopy":
        bark=mat("warm bark",(.34,.17,.075),0,.82); M["bark"]=bark
        for j,col in enumerate([(.15,.40,.055),(.25,.57,.055),(.42,.70,.09)]): M["leaf"+str(j)]=mat("leaf"+str(j),col,0,.70)
        rod("Trunk",(0,0,0),(0,0,1.25),.095,"bark")
        for j in range(7):
            a=j*math.tau/7; x=.32*math.cos(a); y=.32*math.sin(a); z=1.15+.14*(j%2)
            rod("Branch",(0,0,.65),(x,y,z),.035,"bark")
            sphere("Canopy cluster",(x,y,z),(.37,.35,.39),"leaf"+str(j%3))
        sphere("Crown",(0,0,1.55),(.48,.43,.42),"leaf2")
    else:
        M["orange"]=mat("delivery orange",(1,.26,.035),.1,.32)
        cube("Rounded body",(0,0,.31),(1.12,.53,.37),"blue" if key=="truck" else "orange",.12)
        cube("Cabin",(-.27,0,.60),(.54,.49,.38),"white",.10)
        cube("Windshield",(-.545,0,.62),(.025,.40,.19),"glass",.01)
        for side in [-1,1]:
            cube("Side window",(-.30,side*.25,.64),(.28,.024,.17),"glass",.01)
            for x in [-.34,.34]:
                wheel=cyl("Rounded tire",(x,side*.27,.18),.16,.12,"rubber",True)
                cyl("Wheel hub",(x,side*.34,.18),.08,.025,"steel",True)
        if key=="truck":
            cube("Cargo pod",(.25,0,.62),(.61,.56,.61),"blue",.07)
            for x,z,r in [(.12,.62,.10),(.24,.70,.14),(.38,.62,.10)]:
                sphere("Cloud logo",(x,-.29,z),(r,.025,r*.8),"white")
        for y in [-.17,.17]: cube("Headlamp",(-.57,y,.31),(.035,.11,.08),"white",.012)
# Production module has access to the shared mesh and material helpers.
exec(compile(Path(__file__).with_name("production_art.py").read_text(),"production_art.py","exec"))
exec(compile(Path(__file__).with_name("rc76_world.py").read_text(),"rc76_world.py","exec"))
for key in PRODUCTION_KEYS:
    reset(); h=production_prop(key); diorama_recolor(); export("prop_"+key); icon("prop_"+key,h)
exec(compile(Path(__file__).with_name("rc71_art.py").read_text(),"rc71_art.py","exec"))
for n in [6,8,10,12]:
    for roof in [False,True]:
        reset(); campus_shell(n,roof); diorama_recolor(); export(("campus_roof_" if roof else "campus_shell_")+str(n))
exec(compile(Path(__file__).with_name("rc72_characters.py").read_text(),"rc72_characters.py","exec"))
exec(compile(Path(__file__).with_name("rc73_pilot.py").read_text(),"rc73_pilot.py","exec"))
exec(compile(Path(__file__).with_name("rc74_diorama.py").read_text(),"rc74_diorama.py","exec"))
for role in ["technician","server","office","manager"]:
    reset()
    rig,h=rc74_engineer(role); pilot_export(rig,"staff_"+role)
    lighting(h)
    scene=bpy.context.scene
    scene.cycles.samples=80
    scene.render.resolution_x=640; scene.render.resolution_y=640
    scene.view_settings.view_transform="AgX"
    scene.view_settings.look="None"
    scene.view_settings.exposure=.25
    scene.camera.location=(2.1,-5,2.0)
    scene.camera.rotation_euler=(Vector((0,0,h*.50))-scene.camera.location).to_track_quat("-Z","Y").to_euler()
    scene.camera.data.ortho_scale=1.48
    scene.render.filepath=str(OUT/("staff_"+role+".png"))
    bpy.ops.render.render(write_still=True)
    if role=="technician":
        scene.camera.location=(0,-5,1.1)
        scene.camera.rotation_euler=(Vector((0,0,h*.50))-scene.camera.location).to_track_quat("-Z","Y").to_euler()
        scene.render.filepath=str(OUT/"pilot-front.png"); bpy.ops.render.render(write_still=True)
        scene.camera.location=(5,0,1.3)
        scene.camera.rotation_euler=(Vector((0,0,h*.50))-scene.camera.location).to_track_quat("-Z","Y").to_euler()
        scene.render.filepath=str(OUT/"pilot-side.png"); bpy.ops.render.render(write_still=True)
# Replace legacy character prop files with the corresponding new production art.
import shutil
for key,role in [("technician","technician"),("office_worker","office")]:
    for ext in ["glb","png"]:
        shutil.copyfile(OUT/("staff_"+role+"."+ext),OUT/("prop_"+key+"."+ext))
for key in ["fascia","canopy","car","truck"]:
    reset()
    if key=="canopy": diorama_tree()
    else: prop(key)
    if key in ["car","truck"]: diorama_vehicle_details()
    diorama_recolor(); export("prop_"+key)
for i,name in enumerate(NAMES):
    reset(); h=equipment(i); key=f"equipment_{i:02d}"
    if i in [0,1,2]: diorama_rack_details(h)
    diorama_recolor(); export(key); icon(key,h)
reset(); extra_palette(); cloud(0,0,.55,1.45); diorama_recolor(); icon("hud_mascot",1.12)
for key in ["equipment","rooms","staff","clients","upgrade","expand"]:
    if key=="staff":
        import shutil
        shutil.copyfile(OUT/"staff_technician.png",OUT/"dock_staff.png")
        continue
    reset(); h=dock(key); diorama_recolor(); icon("dock_"+key,h)
(OUT/"manifest.json").write_text(json.dumps({"version":11,"staff_style":"painted_skeletal","art_direction":"painted_diorama","campus_sizes":[6,8,10,12],"staff_roles":["technician","server","office","manager"],"props":PRODUCTION_KEYS,"equipment":NAMES,"dock":["equipment","rooms","staff","clients","upgrade","expand"]},indent=2))

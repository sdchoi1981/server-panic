"""Independent fixed-camera 2.5D visual benchmark. Blender renders all art from original geometry."""
import bpy, math, json, random
from pathlib import Path
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
OUT=Path(__file__).resolve().parent.parent/"Assets"/"Generated"
OUT.mkdir(parents=True,exist_ok=True)
R=random.Random(81)
M={}
def mat(key,hex,rough=.42,metal=0,em=0):
    rgb=[int(hex[i:i+2],16)/255 for i in (0,2,4)]
    rgb=[v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4 for v in rgb]
    m=bpy.data.materials.new(key);m.use_nodes=True
    n=m.node_tree.nodes.get("Principled BSDF")
    n.inputs["Base Color"].default_value=(*rgb,1);n.inputs["Roughness"].default_value=rough;n.inputs["Metallic"].default_value=metal
    if em:
        n.inputs["Emission Color"].default_value=(*rgb,1);n.inputs["Emission Strength"].default_value=em
    M[key]=m
for key,col,rough,em in [
    ("cream","fff0dd",.37,0),("ivory","fff9eb",.38,0),("blue","128edb",.30,0),("navy","213b60",.31,0),
    ("rack","344d76",.30,0),("dark","172a44",.45,0),("cyan","49e8ff",.27,2.8),("amber","ffc04b",.35,1.2),
    ("glass","72c8e4",.20,0),("warm","ffdf9a",.32,.45),("wood","deb18a",.48,0),
    ("floor","f3e8d8",.50,0),("tile","c8dbe4",.48,0),("road","647891",.64,0),("grass","9bc456",.77,0),
    ("leaf1","639b32",.62,0),("leaf2","8ec447",.59,0),("leaf3","bddc5c",.59,0),("bark","98623f",.66,0),
    ("pink1","ef88ad",.56,0),("pink2","ffc3d9",.55,0),("pink3","ffdce8",.53,0),("orange","f7a43b",.35,0),
    ("skin","f3b58b",.50,0),("hair","6d3c2c",.52,0),("white","ffffff",.40,0),("black","272238",.35,0),
    ("water","26bbef",.22,.25),("green","43ba68",.40,0),("steel","92adc7",.40,0)
]:mat(key,col,rough,0,em)
def objmat(o,key):
    o.data.materials.append(M[key]);return o
def box(name,p,d,key,r=.06):
    bpy.ops.mesh.primitive_cube_add(size=1,location=p)
    o=bpy.context.object;o.name=name;o.dimensions=d
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    objmat(o,key)
    if r:
        b=o.modifiers.new("Soft manufactured radius","BEVEL");b.width=min(r,min(d)*.46);b.segments=6
        n=o.modifiers.new("Weighted normals","WEIGHTED_NORMAL");n.keep_sharp=True
    return o
def ball(name,p,s,key):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=12,location=p)
    o=bpy.context.object;o.name=name;o.scale=s;objmat(o,key)
    for f in o.data.polygons:f.use_smooth=True
    return o
def cyl(name,p,r,h,key):
    bpy.ops.mesh.primitive_cylinder_add(vertices=48,radius=r,depth=h,location=p)
    o=bpy.context.object;o.name=name;objmat(o,key)
    b=o.modifiers.new("Rounded rim","BEVEL");b.width=min(.035,h*.23);b.segments=4
    o.modifiers.new("Normals","WEIGHTED_NORMAL")
    return o
def rod(name,a,b,r,key):
    a,b=Vector(a),Vector(b);v=b-a;o=cyl(name,(a+b)/2,r,v.length,key)
    o.rotation_euler=v.to_track_quat("Z","Y").to_euler();return o
def tube(name,points,r,key):
    cr=bpy.data.curves.new(name,"CURVE");cr.dimensions="3D";cr.resolution_u=16;cr.bevel_depth=r;cr.bevel_resolution=4
    s=cr.splines.new("BEZIER");s.bezier_points.add(len(points)-1)
    for bp,p in zip(s.bezier_points,points):bp.co=p;bp.handle_left_type="AUTO";bp.handle_right_type="AUTO"
    o=bpy.data.objects.new(name,cr);bpy.context.collection.objects.link(o);objmat(o,key)
def label(text,p,size,key):
    cr=bpy.data.curves.new(text,"FONT");cr.body=text;cr.align_x="CENTER";cr.align_y="CENTER";cr.size=size;cr.extrude=.008;cr.bevel_depth=.002
    o=bpy.data.objects.new(text,cr);bpy.context.collection.objects.link(o);o.location=p;o.rotation_euler=(math.pi/2,0,0);objmat(o,key)
def tree(x,y,pink=False,scale=1):
    colors=["pink1","pink2","pink3"] if pink else ["leaf1","leaf2","leaf3"]
    cyl("Tree trunk",(x,y,.48*scale),.105*scale,.96*scale,"bark")
    for j in range(16):
        a=j*2.399963;u=(j+.5)/16;ph=math.acos(1-2*u)
        rr=.43*math.sin(ph)*scale;z=(1.32+.43*math.cos(ph))*scale
        s=(.30+.04*math.sin(j*2.1))*scale
        ball("Sculpted crown",(x+rr*math.cos(a),y+rr*math.sin(a),z),(s*1.1,s,s),colors[j%3])
def planter(x,y,l=1.1):
    box("Cream ceramic trough",(x,y,.15),(l,.45,.30),"cream",.10)
    for i in range(max(3,int(l*6))):
        xx=x-l*.40+i*l*.80/(max(3,int(l*6))-1)
        ball("Low shrub",(xx,y,.35),(.16,.16,.15),"leaf2")
        for j in range(3):
            a=j*math.tau/3
            ball("Flower petal",(xx+.075*math.cos(a),y+.075*math.sin(a),.47),(.075,.075,.055),"pink2" if i%2 else "pink1")
        ball("Flower heart",(xx,y,.49),(.035,.035,.035),"amber")
def lamp(x,y):
    cyl("Lamp base",(x,y,.06),.14,.12,"navy");rod("Lamp pole",(x,y,.12),(x,y,.91),.038,"navy")
    cyl("Lantern",(x,y,1.00),.11,.18,"warm");cyl("Cap",(x,y,1.13),.13,.09,"navy")
def desk(x,y):
    box("Desk",(x,y,.60),(1.28,.64,.13),"wood",.065)
    for xx in [-.48,.48]:
        box("Desk cabinet",(x+xx,y,.29),(.25,.50,.55),"ivory",.055)
    box("Monitor",(x,y+.19,.92),(.53,.12,.36),"navy",.045)
    box("Screen",(x,y+.116,.92),(.43,.026,.26),"cyan",.019)
    box("Keyboard",(x,y-.11,.69),(.40,.17,.038),"white",.016)
    cyl("Chair pedestal",(x,y-.59,.19),.19,.07,"steel")
    box("Chair seat",(x,y-.59,.39),(.45,.43,.13),"orange",.06)
    box("Chair back",(x,y-.77,.60),(.45,.12,.39),"orange",.055)
def campus():
    # Dense composition with genuine ray-traced indirect light and shadow.
    box("World",(0,0,-.42),(200,200,.30),"grass",.03)
    box("City block",(-.4,.1,-.19),(13.5,10.6,.30),"cream",.14)
    for y in [-4.25,4.25]:
        box("Street",(0,y,-.02),(25,1.55,.12),"road",.03)
        for i in range(-12,13):box("Lane dash",(i*.90,y,.054),(.44,.045,.012),"amber",.005)
    for x in [-6.2,5.4]:
        box("Side street",(x,0,-.02),(1.42,16,.12),"road",.03)
        for j in range(-7,8):box("Lane dash",(x,j*.88,.054),(.045,.43,.012),"amber",.005)
    box("Campus rounded plinth",(-.4,0,.12),(10.2,6.6,.37),"cream",.17)
    box("Office floor",(-3.25,0,.33),(3.0,6.0,.09),"floor",.03)
    box("Server floor",(1.38,0,.33),(6.25,6.0,.09),"tile",.03)
    for x in range(-1,5):
        for y in range(-3,3):
            box("Raised floor tile",(x-.10,y+.50,.387),(.96,.96,.035),"tile" if y%2 else "ivory",.012)
    # Front low window and continuous back structural fascia.
    for x in [-4.8,4.0]:
        high=x<0;h=1.74 if high else .67
        box("Side wall base",(x,0,.48),(.19,6.1,.30),"ivory",.075)
        for j in range(6):
            y=j-2.5
            box("Side glass",(x,y,.64+h/2),(.08,.90,h),"glass",.028)
            box("Blue mullion",(x,y-.48,.64+h/2),(.13,.07,h+.10),"blue",.025)
        box("Rounded side fascia",(x,0,.64+h+.10),(.45,6.25,.32),"ivory",.14)
    for y in [-3.0,3.0]:
        high=y>0;h=1.74 if high else .67
        box("Facade base",(-.4,y,.48),(9.0,.19,.30),"ivory",.075)
        for j in range(9):
            x=j-4.4
            if not high and abs(x+.4)<1:continue
            box("Warm glass",(x,y,.64+h/2),(.90,.075,h),"glass" if high else "warm",.028)
            box("Mullion",(x-.48,y,.64+h/2),(.08,.13,h+.10),"blue",.025)
        box("Rounded fascia",(-.4,y,.64+h+.10),(9.15,.42,.32),"ivory",.14)
        box("Blue trim",(-.4,y-.23,.64+h+.02),(8.84,.045,.075),"cyan",.027)
    for x in [-1.0,.35]:
        box("Door glass",(x,-3.17,.90),(1.19,.14,1.30),"warm",.06)
        box("Brass door pull",(x+.36,-3.27,.83),(.055,.065,.28),"amber",.025)
    box("Entrance canopy",(-.40,-3.27,1.54),(3.15,.83,.25),"orange",.115)
    for x,z,rr in [(-1.05,1.78,.53),(-.40,2.04,.73),(.25,1.78,.53)]:
        ball("Cloud sign",(x,-3.48,z),(rr,.26,rr*.74),"blue")
    box("Cloud sign foot",(-.40,-3.49,1.78),(2.16,.33,.48),"blue",.17)
    label("DATA CENTER",(-.40,-3.80,1.94),.23,"white")
    label("TYCOON",(-.40,-3.79,1.67),.22,"amber")
    for x in [-3.5,-2.0]:
        desk(x,2.12)
    box("Lounge rug",(-3.35,-1.80,.405),(2.48,1.67,.035),"wood",.05)
    box("Sofa base",(-3.79,-1.78,.67),(1.55,.72,.43),"orange",.18)
    box("Sofa back",(-3.79,-1.43,.99),(1.55,.27,.63),"orange",.12)
    for x in [-4.45,-3.12]:box("Sofa arm",(x,-1.80,.85),(.25,.74,.36),"amber",.10)
    cyl("Coffee table",(-3.65,-2.43,.54),.33,.08,"ivory");cyl("Table leg",(-3.65,-2.43,.47),.09,.16,"wood")
    # Wall-mounted operations screens and visible roof-edge HVAC.
    for x in [-3.2,-1.9]:
        box("Operations monitor",(x,2.86,1.67),(1.15,.10,.55),"navy",.05)
        for j in range(5):
            h=.10+j*.045
            box("Live bar",(x-.40+j*.17,2.797,1.46+h/2),(.10,.024,h),"cyan",.008)
    for x in [1.9,3.2]:
        box("Rounded HVAC",(x,2.85,2.60),(.95,.74,.26),"ivory",.12)
        cyl("Fan recess",(x,2.85,2.76),.25,.06,"steel");cyl("Fan inner",(x,2.85,2.80),.18,.04,"dark")
    for x in [-4.2,-2.75,1.7,3.2]:planter(x,-3.60,1.15);lamp(x,-3.91)
    for x,y in [(-5.1,-3.4),(-5.1,2.8),(4.6,2.8),(5.0,-2.6),(-5.4,5.2),(4.5,5.2),(-3.4,-5.4),(3.2,-5.5)]:
        tree(x,y,pink=(y<0 and (x<0 or x>4)),scale=1.1)
    for x in [-5,-3.4,-1.8,0,1.8,3.6,5.1]:planter(x,-5.2,1.35)
    # Park fountain at front right.
    fx,fy=4.75,-4.75
    cyl("Fountain plinth",(fx,fy,.08),.78,.16,"cream");cyl("Pool",(fx,fy,.20),.70,.13,"ivory");cyl("Water",(fx,fy,.28),.60,.035,"water")
    cyl("Central spout",(fx,fy,.39),.15,.22,"ivory")
    for j in range(6):
        a=j*math.tau/6;tube("Water arc",[(fx,fy,.50),(fx+.16*math.cos(a),fy+.16*math.sin(a),.96),(fx+.46*math.cos(a),fy+.46*math.sin(a),.30)],.027,"cyan")
    # Low pastel urban blocks keep the campus dominant.
    for i in range(6):
        x=-7.1+i*2.8;y=6.3;h=1.8+(i%3)*.38
        box("Neighborhood building",(x,y,h/2),(2.1,1.9,h),"ivory",.12)
        box("Roof cornice",(x,y,h+.06),(2.24,2.02,.20),"blue",.09)
        for j in range(3):
            for row in range(2):
                box("Sunlit window",(x-.66+j*.66,y-1.0,.53+row*.63),(.42,.10,.44),"warm" if (i+j)%2==0 else "glass",.05)
        tree(x,y-1.8,False,.72)
def rack():
    box("Isolation base",(0,0,.07),(.84,.85,.14),"dark",.06)
    box("Rounded rack shell",(0,0,.75),(.88,.84,1.40),"rack",.19)
    box("Recessed front panel",(0,-.403,.75),(.70,.10,1.15),"dark",.09)
    for j in range(4):
        z=.32+j*.28
        box("Module",(0,-.475,z),(.60,.12,.21),"navy",.065)
        box("Cyan luminous module",(-.07,-.544,z),(.40,.035,.09),"cyan",.04)
        ball("Amber indicator",(.20,-.55,z),(.045,.022,.045),"amber")
    for j in range(3):box("Crown vent",(-.19+j*.19,0,1.457),(.09,.35,.026),"dark",.012)
    for j in range(4):box("Side vent",(.445,0,.35+j*.16),(.030,.40,.045),"navy",.014)
    box("Side light",(.454,0,1.06),(.030,.35,.08),"cyan",.032)
def worker():
    for x in [-.13,.13]:
        ball("Boot",(x,-.055,.10),(.14,.20,.11),"navy")
        ball("Trouser leg",(x,0,.25),(.105,.115,.21),"navy")
    ball("Uniform body",(0,0,.48),(.28,.19,.32),"blue")
    for s in [-1,1]:
        ball("Sleeve",(s*.27,0,.50),(.115,.13,.19),"blue")
        ball("Hand",(s*.29,-.02,.34),(.095,.09,.105),"skin")
        box("Safety strap",(s*.115,-.176,.52),(.07,.038,.34),"orange",.025)
    ball("Large sculpted head",(0,-.01,.96),(.34,.28,.34),"skin")
    ball("Hair",(0,.035,1.11),(.34,.28,.20),"hair")
    for s in [-1,1]:
        ball("Ear",(s*.32,-.015,.94),(.07,.075,.10),"skin")
        ball("Eye white",(s*.125,-.267,.98),(.075,.034,.092),"white")
        ball("Iris",(s*.125,-.296,.98),(.047,.024,.062),"hair")
        ball("Pupil",(s*.125,-.315,.98),(.027,.015,.040),"black")
        ball("Catchlight",(s*.125-.012,-.328,1.004),(.015,.008,.018),"white")
        tube("Brow",[(s*.07,-.272,1.09),(s*.13,-.281,1.11),(s*.19,-.26,1.09)],.015,"hair")
    ball("Nose",(0,-.282,.90),(.063,.060,.063),"skin")
    tube("Smile",[(-.085,-.259,.84),(0,-.29,.81),(.085,-.259,.84)],.014,"hair")
    ball("White helmet",(0,.00,1.25),(.37,.31,.21),"white")
    ball("Visor",(0,-.09,1.20),(.40,.36,.038),"white")
def clear():
    bpy.ops.object.select_all(action="SELECT");bpy.ops.object.delete(use_global=False)
def render(name,target,scale,width,height,transparent):
    scene=bpy.context.scene;scene.render.engine="CYCLES";scene.cycles.samples=48;scene.cycles.use_denoising=True
    scene.cycles.adaptive_threshold=.035
    scene.render.resolution_x=width;scene.render.resolution_y=height;scene.render.resolution_percentage=100
    scene.render.film_transparent=transparent;scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGBA"
    scene.world.use_nodes=True;scene.world.node_tree.nodes["Background"].inputs[0].default_value=(.48,.62,.85,1);scene.world.node_tree.nodes["Background"].inputs[1].default_value=.45
    scene.view_settings.view_transform="AgX";scene.view_settings.look="None";scene.view_settings.exposure=.35
    target=Vector(target)
    for key,offset,power,color,size in [("Key",(-6,-8,12),2400,(1,.83,.65),8),("Fill",(7,-2,8),900,(.70,.88,1),7),("Rim",(1,8,9),1700,(1,.95,.80),6)]:
        # Sprite and world use the same relative light directions.
        light=bpy.data.lights.new(key,"AREA");light.energy=power;light.color=color;light.shape="DISK";light.size=size
        o=bpy.data.objects.new(key,light);scene.collection.objects.link(o);o.location=target+Vector(offset);o.rotation_euler=(target-o.location).to_track_quat("-Z","Y").to_euler()
    data=bpy.data.cameras.new("Fixed isometric");cam=bpy.data.objects.new("Fixed isometric",data);scene.collection.objects.link(cam)
    cam.location=target+Vector((10,-15,12));cam.rotation_euler=(target-cam.location).to_track_quat("-Z","Y").to_euler();data.type="ORTHO";data.ortho_scale=scale;scene.camera=cam
    bpy.context.view_layer.update()
    scene.render.filepath=str(OUT/(name+".png"));bpy.ops.render.render(write_still=True)
    return scene,cam
def point(scene,cam,p,w,h):
    a=world_to_camera_view(scene,cam,Vector(p));return [round(a.x*w,2),round((1-a.y)*h,2)]

# Export actual independently editable mesh assets rather than a flattened campus picture.
def marker(name,p):
    o=bpy.data.objects.new(name,None);bpy.context.collection.objects.link(o);o.location=p
def export(name):
    bpy.ops.object.select_all(action="SELECT")
    op=bpy.ops.export_scene.fbx
    props=set(op.get_rna_type().properties.keys())
    print("FBX exporter options:", sorted(props), flush=True)
    # Each scene contains only the desired geometry and placement markers.
    # No selection-only option is necessary, including on newer FBX exporters.
    options={"filepath":str(OUT/(name+".fbx")),"axis_forward":"-Z","axis_up":"Y","apply_unit_scale":True,"bake_anim":False,"add_leaf_bones":False}
    result=op(**{k:v for k,v in options.items() if k in props})
    if "FINISHED" not in result or not (OUT/(name+".fbx")).is_file():
        raise RuntimeError("FBX export failed: "+name)
    print("Exported",name,(OUT/(name+".fbx")).stat().st_size,flush=True)
clear();campus()
for j,y in enumerate([-1.95,-.65,.65,1.95]):
    for k,x in enumerate([-1.23,.06,1.35,2.64]):
        marker("Slot_%02d"%(j*4+k),(x,y,.43))
marker("Staff_00",(-2.5,-.65,.40))
marker("Staff_01",(.06,-1.30,.43))
marker("CameraTarget",(1.1,-.05,.7))
marker("CameraPosition",(11.1,-15.05,11.7))
export("Campus")
clear();rack();export("Rack")
render("RackIcon",(0,0,.67),2.1,384,384,True)
clear();worker();export("Worker")
render("WorkerIcon",(0,0,.67),2.1,384,384,True)
print("Unity FBX exports and independent icons created")

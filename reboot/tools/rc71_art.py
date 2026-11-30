"""RC71: scale-specific continuous campus shells and articulated original staff meshes."""
def perimeter(n):
    # Coordinates are Blender x/y, with y = -Godot z.
    left,right=-2.28,n+.20
    bottom,top=-n-.20,.20
    r=.85
    pts=[]
    for cx,cy,start in [(right-r,bottom+r,-math.pi/2),(right-r,top-r,0),(left+r,top-r,math.pi/2),(left+r,bottom+r,math.pi)]:
        for i in range(13):
            a=start+math.pi/2*i/12
            pts.append((cx+r*math.cos(a),cy+r*math.sin(a)))
    return pts
def band(name,pts,z0,z1,width,material,closed=False):
    # Swept rectangular section follows the perimeter with actual curved corners.
    verts=[]; faces=[]
    for i,(x,y) in enumerate(pts):
        a=Vector(pts[max(0,i-1)] if not closed else pts[(i-1)%len(pts)])
        b=Vector(pts[min(len(pts)-1,i+1)] if not closed else pts[(i+1)%len(pts)])
        t=(b-a).normalized(); normal=Vector((t.y,-t.x))
        for w,z in [(-width/2,z0),(width/2,z0),(width/2,z1),(-width/2,z1)]:
            verts.append((x+normal.x*w,y+normal.y*w,z))
    count=len(pts)
    for i in range(count if closed else count-1):
        k=(i+1)%count
        for j in range(4):
            q=(j+1)%4; faces.append((i*4+j,k*4+j,k*4+q,i*4+q))
    if not closed: faces.extend([(3,2,1,0),tuple((count-1)*4+j for j in range(4))])
    mesh=bpy.data.meshes.new(name); mesh.from_pydata(verts,[],faces); mesh.update()
    o=bpy.data.objects.new(name,mesh); bpy.context.collection.objects.link(o)
    return finish(o,name,material,min(.038,width*.18,(z1-z0)*.20))
def slab(name,pts,z0,z1,material):
    count=len(pts)
    verts=[(x,y,z) for z in [z0,z1] for x,y in pts]
    faces=[tuple(reversed(range(count))),tuple(range(count,count*2))]
    for i in range(count):
        j=(i+1)%count; faces.append((i,j,j+count,i+count))
    m=bpy.data.meshes.new(name); m.from_pydata(verts,[],faces); m.update()
    o=bpy.data.objects.new(name,m); bpy.context.collection.objects.link(o)
    return finish(o,name,material,.045)
def glazing(name,pts,z0,z1):
    band(name,pts,z0,z1,.035,"pane")
    for i,(x,y) in enumerate(pts):
        if i%6==0 or i==len(pts)-1:
            cube("Rounded glazing mullion",(x,y,(z0+z1)/2),(.075,.075,z1-z0+.08),"blue",.021)
    for i in range(len(pts)-1):
        a=Vector(pts[i]); b=Vector(pts[i+1]); length=(b-a).length
        if length>1.2:
            for j in range(1,math.ceil(length)):
                p=a.lerp(b,j/math.ceil(length))
                cube("Window mullion",(p.x,p.y,(z0+z1)/2),(.075,.075,z1-z0+.08),"blue",.021)
def campus_shell(n,roof=False):
    extra_palette()
    pts=perimeter(n)
    # Left and far sides stay high, near and right sides stay cut away.
    back=pts[25:52]
    front=pts[51:]+pts[:26]
    if not roof:
        slab("Continuous curved foundation",pts,-.21,.015,"cream")
        band("Rounded low facade",pts,.08,.31,.28,"pearl",True)
        band("Blue inset foundation",pts,.035,.075,.30,"blue",True)
        glazing("Cutaway low glazing",front,.34,.74)
        band("Rounded front window cap",front,.72,.91,.31,"pearl")
        band("Front cyan signature",front,.75,.79,.25,"led")
        glazing("High glass walls",back,.34,1.78)
        band("Swept upper cream fascia",back,1.70,2.12,.48,"pearl")
        band("Cyan signature band",back,1.76,1.82,.49,"led")
        for x in [n*.60,n*.82]:
            cube("Visible roof-edge fan plinth",(x,-.18,2.13),(.61,.65,.12),"pearl",.055)
            cyl("Visible roof-edge fan",(x,-.18,2.22),.22,.08,"steel")
            cyl("Fan dark inset",(x,-.18,2.27),.17,.025,"black")
        for x in [-1.98,n-.09]:
            for y in [-.10,-n+.10]:
                cube("Curved structural pier",(x,y,.53),(.23,.23,1.02),"pearl",.075)
    else:
        glazing("Full height front enclosure",front,.87,1.78)
        band("Upper perimeter fascia",front,1.76,2.05,.34,"pearl")
        band("Upper cyan trim",front,1.78,1.84,.36,"led")
        slab("Rounded roof cap",pts,2.04,2.25,"pearl")
        band("Continuous rooftop parapet",pts,2.25,2.42,.22,"white",True)
        for i in range(3):
            x=.65+(n-1.3)*i/2
            cube("Rooftop HVAC cabinet",(x,-.87,2.49),(.82,.76,.30),"white",.075)
            cyl("Fan recess",(x,-.87,2.65),.28,.045,"black")
            for j in range(6):
                a=j*math.tau/6
                blade=cube("Rooftop fan blade",(x+.11*math.cos(a),-.87+.11*math.sin(a),2.68),(.23,.065,.025),"steel",.009)
                blade.rotation_euler.z=a
            cyl("Fan center",(x,-.87,2.70),.08,.035,"blue")
        for i in range(3):
            x=.7+(n-1.4)*i/2
            for j in range(3):
                y=-2.05-j*.36
                cube("Roof solar panel",(x,y,2.34),(.90,.30,.085),"blue",.02)
                for k in [-1,0,1]: cube("Solar cell divider",(x+k*.23,y,2.387),(.018,.27,.008),"steel",.002)
        for j in range(max(3,n-1)):
            x=-1.65+j*.73
            cube("Rooftop garden bed",(x,-n+.39,2.33),(.65,.48,.16),"cream",.06)
            for k in [-1,0,1]: sphere("Rooftop foliage",(x+k*.17,-n+.39,2.48),(.15,.18,.16),"lime" if k==0 else "leaf")
def pivot(name,location,objects,parent=None):
    joint=bpy.data.objects.new(name,None); bpy.context.collection.objects.link(joint)
    joint.location=location
    if parent: joint.parent=parent
    bpy.context.view_layer.update()
    for obj in objects:
        world=obj.matrix_world.copy(); obj.parent=joint; obj.matrix_world=world
    return joint
def staff_rig(role):
    extra_palette()
    # Existing approved character geometry is retained, with richer role variants and real limb pivots.
    if role=="server":
        M["uniform"]=mat("server blue",(.025,.38,.85),0,.48)
        M["gold"]=mat("server white helmet",(.86,.92,1),.10,.33)
    elif role=="manager":
        M["uniform"]=mat("manager navy",(.04,.09,.22),0,.45)
        M["skin"]=mat("manager complexion",(.48,.25,.14),0,.58)
    elif role=="office":
        M["skin"]=mat("office complexion",(.83,.56,.37),0,.58)
    character(office=role in ["office","manager"])
    if role=="manager":
        # Manager is a distinct tailored-jacket model, not a duplicate office worker.
        for obj in list(bpy.context.scene.objects):
            if obj.type!="MESH": continue
            if obj.name.startswith(("Body","Sleeve")):
                obj.data.materials.clear(); obj.data.materials.append(M["uniform"])
            if obj.name.startswith("Bun"):
                bpy.data.objects.remove(obj,do_unlink=True)
            elif obj.name.startswith("Hair sweep"):
                obj.scale.z*=.65
            elif obj.name.startswith("Tablet"):
                obj.scale*=.75
        cube("White shirt insert",(0,-.132,.47),(.095,.025,.17),"pearl",.012)
        cube("Orange tie",(0,-.153,.46),(.038,.016,.12),"gold",.009)
        for side in [-1,1]:
            lapel=cube("Jacket lapel",(side*.065,-.151,.49),(.055,.025,.16),"steel",.009)
            lapel.rotation_euler.y=side*.23
        for side in [-1,1]:
            tube("Glasses rim",[(side*.087+.047*math.cos(k*math.tau/12),-.220,.765+.056*math.sin(k*math.tau/12)) for k in range(13)],.008,"shell")
        rod("Glasses bridge",(-.04,-.221,.77),(.04,-.221,.77),.009,"shell")
    objs=[o for o in bpy.context.scene.objects if o.type=="MESH"]
    root=pivot("StaffRig",(0,0,0),[])
    def choose(prefix,side): return [o for o in objs if o.name.startswith(prefix) and o.location.x*side>0]
    used=set()
    for side,suffix in [(-1,"L"),(1,"R")]:
        leg=choose(("Boot","Trouser leg"),side)
        arm=choose(("Sleeve","Hand"),side)
        used.update(leg+arm)
        pivot("Leg"+suffix,(side*.10,0,.32),leg,root)
        pivot("Arm"+suffix,(side*.19,0,.55),arm,root)
    head=[o for o in objs if o not in used and o.location.z>.57]
    used.update(head)
    pivot("HeadJoint",(0,0,.61),head,root)
    bpy.context.view_layer.update()
    for obj in objs:
        if obj in used: continue
        world=obj.matrix_world.copy(); obj.parent=root; obj.matrix_world=world
    if role=="server":
        # Add a tablet to the hand group.
        tablet=cube("Engineer tablet",(.25,-.14,.40),(.18,.045,.22),"blue",.02)
        world=tablet.matrix_world.copy(); tablet.parent=bpy.data.objects["ArmR"]; tablet.matrix_world=world
    return 1.09
